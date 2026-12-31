import SwiftUI
import AppKit

final class Delegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }
}

@main
struct RaccordApp: App {
    @NSApplicationDelegateAdaptor(Delegate.self) var delegate
    @StateObject private var model = Workspace()

    var body: some Scene {
        Window("Raccord", id: "principal") {
            Dashboard(model: model).frame(minWidth: 970, minHeight: 650)
        }
        .defaultSize(width: 1110, height: 790)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Choisir un fichier…") { model.load(folder: false) }
                    .keyboardShortcut("o")
                    .disabled(model.operation != nil || model.message != nil)
                Button("Choisir un dossier…") { model.load(folder: true) }
                    .keyboardShortcut("o", modifiers: [.command, .shift])
                    .disabled(model.project.isEmpty || model.demo || model.operation != nil || model.message != nil)
                Divider()
                Button("Démo Ableton Live 12") { model.reset(example: true) }
                    .disabled(model.operation != nil || model.message != nil)
                Button("Démo REAPER") { model.showReaperDemo() }
                    .disabled(model.operation != nil || model.message != nil)
            }
            CommandGroup(replacing: .help) {
                Button("Mode d’emploi de Raccord") { model.message = .help }
                    .disabled(model.message != nil || model.operation != nil)
            }
        }
    }
}
