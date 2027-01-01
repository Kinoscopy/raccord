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
            RaccordHome(model: model).frame(minWidth: 970, minHeight: 650)
        }
        .defaultSize(width: 1220, height: 840)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Projet unique et modèle local") { model.libraryVisible = false }
                    .keyboardShortcut("1", modifiers: [.command, .shift])
                    .disabled(model.operation != nil || model.message != nil)
                Button("Ouvrir un projet unique…") {
                    model.libraryVisible = false
                    model.load(folder: false)
                }
                    .keyboardShortcut("o")
                    .disabled(model.operation != nil || model.message != nil)
                Button("Choisir un dossier…") { model.load(folder: true) }
                    .keyboardShortcut("o", modifiers: [.command, .shift])
                    .disabled(model.libraryVisible || model.project.isEmpty || model.demo || model.operation != nil || model.message != nil)
                Divider()
                Button("Bibliothèque") { model.libraryVisible = true }
                    .keyboardShortcut("b", modifiers: [.command, .shift])
                    .disabled(model.operation != nil || model.message != nil)
                Button("Ouvrir la bibliothèque dans le navigateur") { model.openLibraryInBrowser() }
                    .disabled(model.operation != nil || model.message != nil)
                Divider()
                Button("Démo Ableton Live 12") { model.libraryVisible = false; model.reset(example: true) }
                    .disabled(model.operation != nil || model.message != nil)
                Button("Démo REAPER") { model.libraryVisible = false; model.showReaperDemo() }
                    .disabled(model.operation != nil || model.message != nil)
            }
            CommandGroup(replacing: .help) {
                Button("Mode d’emploi de Raccord") { model.libraryVisible = false; model.message = .help }
                    .disabled(model.message != nil || model.operation != nil)
            }
        }
    }
}
