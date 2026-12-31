import SwiftUI

@main
struct PanelTests {
    @MainActor static func main() throws {
        var passed = 0
        func check(_ ok: Bool) { precondition(ok, "Test \(passed + 1)"); passed += 1 }
        var pending: [(EngineRequest, Connector.Callback)] = []
        var cancelled = 0
        let panel = LocalPanel { request, completion in
            pending.append((request, completion))
            return { cancelled += 1; completion(.failure(.cancelled)) }
        }
        let review = Example.review()
        let row = review.rows[5]
        let brief = Advice.brief(row: row, paths: row.ranked(), review: review)!
        let warning = brief.result!.warning
        check(!warning.isEmpty && brief.text?.contains(warning) == false)
        check(brief.clues.map(\.same) == [1, 0])
        check(brief.clues.map(\.taken) == [false, false])
        check(panel.selected == nil && pending.isEmpty)
        panel.advise(brief)
        panel.select("mistral")
        check(pending.isEmpty && panel.selected == nil)
        panel.refresh()
        panel.refresh()
        check(pending.count == 1 && panel.activity == .listing)
        panel.switchTo(.ollama)
        check(cancelled == 1 && panel.activity == nil)
        pending[0].1(.models(["qwen"]))
        check(panel.models.isEmpty && panel.error == nil)
        panel.refresh()
        check(pending[1].0.engine == .ollama)
        pending[1].1(.models([]))
        check(panel.error == .noModel)
        panel.refresh()
        pending[2].1(.models(["mistral", "qwen"]))
        check(panel.error == nil && panel.selected == nil)
        panel.select("outside")
        check(panel.selected == nil)
        panel.select("mistral")
        check(panel.selected == "mistral")
        panel.advise(brief)
        check(panel.activity == .comparing && brief.result?.warning == warning)
        if case .compare(let chosen, let outgoing) = pending[3].0.operation {
            check(chosen == "mistral" && outgoing == brief)
            let wire = String(decoding: try JSONEncoder().encode(pending[3].0), as: UTF8.self)
            check(![warning, "Voix", "Interview", "Mix", ".wav", "Volumes", "Ancien", "prompt"].contains { wire.contains($0) })
        } else { fatalError("Mauvaise opération") }
        panel.select("qwen")
        pending[3].1(.answer("P2"))
        check(cancelled == 2 && panel.answer == nil && panel.selected == "qwen")
        panel.advise(brief)
        pending[4].1(.answer("P1"))
        check(panel.answer == nil && panel.error == .unsafeReply && panel.activity == nil)
        check(brief.result?.warning == warning)
        check(brief.result?.index == 0 && review.chosen.isEmpty)
        panel.dismiss()
        check(panel.selected == "qwen" && panel.answer == nil)
        panel.advise(brief)
        panel.stop()
        pending[5].1(.answer("P2"))
        check(cancelled == 3 && panel.answer == nil && panel.error == nil)
        panel.refresh()
        pending[6].1(.models(["qwen"]))
        check(panel.selected == "qwen")
        panel.advise(brief)
        pending[7].1(.failure(.changed))
        check(panel.selected == nil && panel.models.isEmpty && panel.error == .changed)
        panel.refresh()
        pending[8].1(.failure(.offline))
        check(panel.error == .offline && panel.activity == nil)
        check(brief.result?.warning == warning && panel.answer == nil)
        panel.refresh()
        pending[9].1(.models(["qwen"]))
        panel.select("qwen")
        panel.advise(brief)
        let control = "Une écoute des extraits permet de repérer une différence de timbre."
        pending[10].1(.answer(control))
        check(panel.answer == control && panel.error == nil)
        check(brief.result?.warning == warning && panel.answer != warning)
        check(brief.result?.index == 0 && review.chosen.isEmpty)
        panel.reset()
        check(panel.engine == .lmStudio && panel.error == nil && panel.models.isEmpty)
        let sync = LocalPanel { _, completion in completion(.models(["a"])); return { fatalError() } }
        sync.refresh()
        sync.select("a")
        check(sync.selected == "a")
        sync.reset()
        check(sync.models.isEmpty && sync.selected == nil)
        print("\(passed) contrôles du sélecteur et de l’annulation réussis.")
    }
}
