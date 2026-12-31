import SwiftUI
import AppKit

// No application lifecycle, NSWindow, captured screen, model or document access.
@main
struct Render {
    @MainActor static func save<V: View>(_ screen: V, as name: String) throws {
        let renderer = ImageRenderer(content: screen.environment(\.colorScheme, .dark)
            .environment(\.locale, Locale(identifier: "fr_FR")))
        renderer.scale = 1
        guard let image = renderer.cgImage else { throw CocoaError(.coderInvalidValue) }
        let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
        try png.write(to: URL(fileURLWithPath: ".build/\(name).png"))
        print("\(name) \(image.width) × \(image.height)")
    }

    @MainActor static func main() throws {
        let w = Workspace()
        w.selected = 5
        try save(Dashboard(model: w, still: true).frame(width: 1110, height: 790), as: "Apercu")
        let panel = LocalPanel { request, completion in
            switch request.operation {
            case .list: completion(.models(["qwen3:8b", "mistral:latest"]))
            case .compare: completion(.answer("Comparer les formes d’onde dans la timeline permet de repérer un décalage au début de la prise."))
            }
            return {}
        }
        try save(DetailSheet(model: w, page: .local, local: panel, still: true), as: "Choix")
        panel.switchTo(.ollama)
        panel.refresh()
        panel.select("qwen3:8b")
        panel.advise(Advice.brief(row: w.active!, paths: w.choices, review: w.review)!)
        try save(DetailSheet(model: w, page: .candidates, local: panel, still: true), as: "Comparaison")
        panel.dismiss()
        w.selected = 1
        try save(DetailSheet(model: w, page: .candidates, local: panel, still: true), as: "SansIndice")
        panel.reset()
        w.showReaperDemo()
        guard w.demo, w.reaper, w.activeUsage != nil, w.comparison != nil else {
            throw CocoaError(.coderInvalidValue)
        }
        try save(Dashboard(model: w, still: true).frame(width: 1110, height: 790), as: "Reaper")
        try save(DetailSheet(model: w, page: .candidates, local: panel, still: true), as: "ReaperComparaison")
    }
}
