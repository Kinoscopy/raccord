import AppKit
import Combine
import SwiftUI
import WebKit

// Seule cette page signée peut être chargée, et seuls ses gestes explicites
// peuvent ouvrir le sélecteur. Aucun chemin du projet natif ne passe en JS.
enum LibraryPage {
    static let page = Bundle.main.url(forResource: "Bibliotheque", withExtension: "html")
    static let channel = "projetNatif"

    static func permits(_ url: URL?, page: URL?, mainFrame: Bool) -> Bool {
        guard mainFrame, let url, let page, page.isFileURL, url.isFileURL,
              url.host == page.host, url.query == nil, url.user == nil,
              url.password == nil, url.port == nil else { return false }
        return url.standardizedFileURL.path == page.standardizedFileURL.path
    }
}

// Chacune des deux vues détient son propre stockage éphémère. Le seul
// fichier lisible par son chargeur est la ressource locale qui lui est dédiée.
@MainActor
class LocalPageNavigation: NSObject, WKNavigationDelegate {
    let page: URL?

    init(page: URL?) { self.page = page }

    func permits(_ url: URL?, _ main: Bool) -> Bool {
        LibraryPage.permits(url, page: page, mainFrame: main)
    }

    func webView(_ web: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard !action.shouldPerformDownload,
              permits(action.request.url, action.targetFrame?.isMainFrame == true) else { return .cancel }
        return .allow
    }

    func webView(_ web: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        guard response.canShowMIMEType, response.response.mimeType == "text/html",
              permits(response.response.url, response.isForMainFrame) else { return .cancel }
        return .allow
    }

    func makeView() -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        config.allowsAirPlayForMediaPlayback = false
        let web = WKWebView(frame: .zero, configuration: config)
        web.underPageBackgroundColor = NSColor(Ink.base)
        web.allowsBackForwardNavigationGestures = false
        web.allowsLinkPreview = false
        web.navigationDelegate = self
        return web
    }

    func load(in web: WKWebView) {
        if let page { web.loadFileURL(page, allowingReadAccessTo: page) }
    }
}

struct LibraryWebView: NSViewRepresentable {
    @ObservedObject var model: Workspace

    @MainActor
    final class Coordinator: LocalPageNavigation, WKUIDelegate, WKScriptMessageHandler {
        private weak var model: Workspace?
        private weak var panel: NSOpenPanel?

        init(model: Workspace) {
            self.model = model
            super.init(page: LibraryPage.page)
        }

        func userContentController(_ content: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == LibraryPage.channel,
                  message.body as? String == "ouvrir",
                  permits(message.frameInfo.request.url, message.frameInfo.isMainFrame),
                  model?.libraryVisible == true, panel == nil else { return }
            model?.libraryVisible = false
        }

        func webView(_ web: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
                     initiatedByFrame frame: WKFrameInfo) async -> [URL]? {
            guard let window = web.window, panel == nil, model?.libraryVisible == true,
                  permits(frame.request.url, frame.isMainFrame) else { return nil }
            let picker = NSOpenPanel()
            panel = picker
            defer { panel = nil }
            picker.canCreateDirectories = false
            picker.canChooseDirectories = parameters.allowsDirectories
            picker.canChooseFiles = !parameters.allowsDirectories
            picker.allowsMultipleSelection = parameters.allowsMultipleSelection && !parameters.allowsDirectories
            picker.resolvesAliases = false
            picker.showsHiddenFiles = false
            picker.treatsFilePackagesAsDirectories = false
            picker.prompt = "Choisir"
            picker.message = parameters.allowsDirectories
                ? "Sélectionne le dossier à analyser localement, y compris ses sous-dossiers."
                : "Choisis les projets à analyser localement."
            guard await picker.beginSheetModal(for: window) == .OK, model?.libraryVisible == true,
                  !picker.urls.isEmpty, picker.urls.allSatisfy({ $0.isFileURL }) else { return nil }
            return picker.urls
        }

        private func failed(_ error: Error) {
            let problem = error as NSError
            if problem.domain == NSURLErrorDomain && problem.code == NSURLErrorCancelled { return }
            model?.libraryUnavailable = true
        }

        func webView(_ web: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            failed(error)
        }

        func webView(_ web: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            failed(error)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            model?.libraryUnavailable = true
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(model: model) }

    func makeNSView(context: Context) -> WKWebView {
        let web = context.coordinator.makeView()
        web.configuration.userContentController.add(context.coordinator, name: LibraryPage.channel)
        web.uiDelegate = context.coordinator
        context.coordinator.load(in: web)
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        web.isHidden = !model.libraryVisible
    }

    static func dismantleNSView(_ web: WKWebView, coordinator: Coordinator) {
        web.configuration.userContentController.removeScriptMessageHandler(forName: LibraryPage.channel)
        web.navigationDelegate = nil
        web.uiDelegate = nil
        web.stopLoading()
    }
}

// Témoin du projet unique. Aucun canal de messages, aucun choix de fichier.
// Les deux seules commandes possibles sont constantes et sans donnée privée.
struct SignalTube: NSViewRepresentable {
    static let page = Bundle.main.url(forResource: "Tube", withExtension: "html")
    let model: Workspace

    @MainActor
    final class Coordinator: LocalPageNavigation {
        private var observations = Set<AnyCancellable>()
        private weak var display: WKWebView?
        private var active = false
        private var pendingPulse = false

        init(model: Workspace) {
            super.init(page: SignalTube.page)
            // Observer directement pour conserver les impulsions brèves, même
            // si SwiftUI regroupe le début et la fin en un seul rendu.
            model.$operation.map { $0 != nil }.removeDuplicates().sink { [weak self] value in
                self?.signal(value)
            }.store(in: &observations)
            model.$query.removeDuplicates().dropFirst().map { _ in () }
                .merge(with: model.$filter.removeDuplicates().dropFirst().map { _ in () })
                .sink { [weak self] in self?.pulse() }.store(in: &observations)
        }

        private func signal(_ value: Bool) {
            active = value
            guard let display else {
                if value { pendingPulse = true }
                return
            }
            display.evaluateJavaScript(value ? "window.signal(true)" : "window.signal(false)", completionHandler: nil)
        }

        private func pulse() {
            if !active { signal(true); signal(false) }
        }

        func webView(_ web: WKWebView, didFinish navigation: WKNavigation!) {
            guard permits(web.url, true) else { return }
            display = web
            if active { signal(true) }
            else if pendingPulse { pulse() }
            pendingPulse = false
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(model: model) }

    func makeNSView(context: Context) -> WKWebView {
        let web = context.coordinator.makeView()
        context.coordinator.load(in: web)
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {}

    static func dismantleNSView(_ web: WKWebView, coordinator: Coordinator) {
        web.navigationDelegate = nil
        web.stopLoading()
    }
}

// Garder les deux vues montées pour conserver la sélection et les calculs
// lors d'un aller-retour entre la bibliothèque et le projet unique.
struct RaccordHome: View {
    @ObservedObject var model: Workspace

    var body: some View {
        ZStack {
            Dashboard(model: model)
                .opacity(model.libraryVisible ? 0 : 1)
                .accessibilityHidden(model.libraryVisible)
                .allowsHitTesting(!model.libraryVisible)
                .disabled(model.libraryVisible)
            Group {
                if LibraryPage.page == nil || model.libraryUnavailable {
                    VStack(spacing: 17) {
                        Label("Bibliothèque indisponible", systemImage: "books.vertical")
                            .font(.title2.bold())
                        Text("Tu peux ouvrir un projet dans l’application ou utiliser la page HTML portable. Après une interruption, sélectionne à nouveau tes fichiers.")
                            .foregroundStyle(Ink.muted).multilineTextAlignment(.center).frame(maxWidth: 450)
                        HStack(spacing: 12) {
                            Button("Projet unique") { model.libraryVisible = false }
                                .buttonStyle(ActionStyle(primary: true))
                            if LibraryPage.page != nil {
                                Button("Recharger la bibliothèque") { model.libraryUnavailable = false }
                                    .buttonStyle(ActionStyle())
                                Button("Ouvrir dans le navigateur") { model.openLibraryInBrowser() }
                                    .buttonStyle(ActionStyle())
                            }
                        }
                    }.frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    LibraryWebView(model: model)
                }
            }
            .opacity(model.libraryVisible ? 1 : 0)
            .accessibilityHidden(!model.libraryVisible)
            .allowsHitTesting(model.libraryVisible)
        }
        .background(Ink.base)
        .foregroundStyle(Ink.text)
        .preferredColorScheme(.dark)
    }
}
