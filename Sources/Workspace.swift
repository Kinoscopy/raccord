import SwiftUI
import UniformTypeIdentifiers
import AppKit

// Releasing the last reference also ends access after a cancelled background task.
private final class Access: @unchecked Sendable {
    let url: URL
    private let scoped: Bool
    init(_ url: URL) {
        self.url = url
        scoped = url.startAccessingSecurityScopedResource()
    }
    deinit { if scoped { url.stopAccessingSecurityScopedResource() } }
}

@MainActor
final class Workspace: ObservableObject {
    @Published var libraryVisible = true
    @Published var libraryUnavailable = false
    @Published private(set) var demo = true
    @Published private(set) var project = Example.source
    @Published private(set) var location = Example.folder
    @Published private(set) var review = Example.review()
    @Published private(set) var referenceCount = Example.references.count
    @Published private(set) var inventoryCount = Example.files.count
    @Published var query = "" { didSet { if oldValue != query { refresh() } } }
    @Published var filter: LinkRow.State? { didSet { if oldValue != filter { refresh() } } }
    @Published private(set) var visible = Example.review().rows
    @Published var selected: Int? = 0 { didSet { if oldValue != selected { updateCandidates() } } }
    @Published var candidate: String? = Example.files.first
    @Published private(set) var choices = [Example.files[0]]
    @Published private(set) var comparison: ComparisonBrief?
    @Published private(set) var priority: ComparisonBrief.Result?
    @Published private(set) var operation: String?
    @Published var failure: String?
    @Published var message: Page?
    enum Page: String, Identifiable {
        case help, summary, candidates, local
        var id: String { rawValue }
    }
    @Published private(set) var sessionID = UUID()
    // Le contexte des pistes reste hors de Review et de ComparisonBrief.
    private var trackUsage: [String: String] = [:]
    private var references: [String] = []
    private var root: Access?
    private var job: Task<Void, Never>?
    private var generation = UUID()

    var ableton: Bool { project.lowercased().hasSuffix(".als") }

    var reaper: Bool {
        let name = project.lowercased()
        return name.hasSuffix(".rpp") || name.hasSuffix(".rpp-bak")
    }

    var activeUsage: String? {
        guard let row = active else { return nil }
        return trackUsage[row.original]
    }

    var active: LinkRow? {
        guard let id = selected, review.rows.indices.contains(id) else { return nil }
        return review.rows[id]
    }

    private func refresh(reset: Bool = false) {
        if trackUsage.isEmpty {
            visible = review.matching(filter, query)
        } else {
            let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
            let exact = term.range(of: #"(?i)^piste [0-9]+$"#, options: .regularExpression) != nil
            visible = review.matching(filter, "").filter { row in
                let usage = trackUsage[row.original] ?? ""
                if exact { return usage.lowercased().hasPrefix(term.lowercased() + " · ") }
                return term.isEmpty || row.original.localizedCaseInsensitiveContains(term)
                    || usage.localizedCaseInsensitiveContains(term)
            }
        }
        if reset || !visible.contains(where: { $0.id == selected }) { selected = visible.first?.id }
        updateCandidates()
    }

    private func updateCandidates() {
        guard let row = active else {
            choices = []; candidate = nil; comparison = nil; priority = nil
            return
        }
        let snapshot = Advice.rankedComparison(row: row, review: review)
        choices = snapshot.paths
        priority = snapshot.brief?.result
        comparison = choices.count <= Advice.maximum ? snapshot.brief : nil
        candidate = review.chosen[row.id] ?? (row.state == .unique ? choices.first : nil)
    }

    func choose(_ path: String?) {
        guard let id = selected, review.choose(path, for: id) else {
            failure = "Ce fichier est déjà retenu pour un autre média."
            return
        }
        refresh()
    }

    func reset(example: Bool) {
        stop()
        sessionID = UUID()
        message = nil
        root = nil
        trackUsage = [:]
        references = []
        demo = example
        failure = nil
        project = example ? Example.source : ""
        location = example ? Example.folder : ""
        referenceCount = example ? Example.references.count : 0
        inventoryCount = example ? Example.files.count : 0
        review = example ? Example.review() : Review()
        query = ""
        filter = nil
        refresh(reset: true)
    }

    func showReaperDemo() {
        do {
            let kit = try ReferenceReader.reaperDemo()
            let rows = Matcher.rows(references: kit.paths, inventory: kit.files)
            reset(example: false)
            demo = true
            project = "Demo-REAPER.rpp"
            location = "Medias"
            trackUsage = kit.usage
            referenceCount = kit.paths.count
            inventoryCount = kit.files.count
            review = Review(rows: rows)
            refresh(reset: true)
            if let row = rows.first(where: { $0.name == "Ambiance.wav" }) {
                selected = row.id
            }
        } catch {
            failure = "Impossible de charger la démonstration REAPER intégrée."
        }
    }

    func stop() {
        generation = UUID()
        job?.cancel()
        job = nil
        operation = nil
    }

    func load(folder: Bool) {
        guard operation == nil, !folder || !references.isEmpty else { return }
        let panel = NSOpenPanel()
        panel.message = folder
            ? "Choisis uniquement le dossier local de tes médias. Ses sous-dossiers seront aussi examinés."
            : "Choisis un set Ableton Live 12 (.als), un projet REAPER (.rpp ou .rpp-bak), un export Final Cut Pro (.fcpxml) ou une liste (.txt)."
        panel.canChooseDirectories = folder
        panel.canChooseFiles = !folder
        panel.resolvesAliases = false
        panel.canCreateDirectories = false
        panel.allowsMultipleSelection = false
        panel.showsHiddenFiles = false
        panel.treatsFilePackagesAsDirectories = false
        if !folder {
            panel.allowedContentTypes = LocalFiles.projectExtensions.compactMap { UTType(filenameExtension: $0) }
        }
        panel.prompt = folder ? "Rechercher ici" : "Lire les références"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        readSelection(url, folder: folder)
    }

    // The production UI calls this only after confirmation in the system panel.
    func readSelection(_ url: URL, folder: Bool) {
        guard operation == nil, !folder || !references.isEmpty else { return }
        failure = nil
        let item = Access(url)
        let token = UUID()
        generation = token
        operation = folder ? "Recherche dans le dossier choisi…" : "Lecture des références…"
        let paths = references
        let work = Task.detached(priority: .userInitiated) { () throws -> ([String], [LinkRow], [String: String]) in
            if !folder {
                let data = try LocalFiles.readList(at: item.url)
                let project = try ReferenceReader.readProject(data: data, extension: item.url.pathExtension)
                return (project.paths, [], project.usage)
            }
            let inventory = try LocalFiles.inventory(at: item.url)
            try Task.checkCancellation()
            return (inventory, Matcher.rows(references: paths, inventory: inventory), [:])
        }
        job = Task {
            let result = await withTaskCancellationHandler(operation: { await work.result },
                                                            onCancel: { work.cancel() })
            guard token == generation else { return }
            operation = nil
            job = nil
            switch result {
            case .success(let (items, rows, usage)):
                if !folder {
                    reset(example: false)
                    project = item.url.lastPathComponent
                    trackUsage = usage
                    references = items
                    referenceCount = items.count
                } else {
                    root = item
                    location = item.url.lastPathComponent
                    inventoryCount = items.count
                    review = Review(rows: rows)
                    filter = nil
                    query = ""
                    refresh(reset: true)
                }
            case .failure(let error):
                failure = (error as? LocalizedError)?.errorDescription
                    ?? "Lecture impossible. Essaie un autre fichier ou un autre dossier local."
            }
        }
    }

    func reveal() {
        guard !demo, let root, let path = candidate,
              active?.candidates.contains(path) == true else { return }
        do {
            let file = try LocalFiles.checkedFile(path, under: root.url)
            NSWorkspace.shared.activateFileViewerSelecting([file])
        } catch {
            failure = "Le fichier ne peut plus être localisé. Sélectionne à nouveau le dossier pour actualiser la liste."
        }
    }
}
