import SwiftUI
import AppKit

enum Ink {
    private static func rgb(_ value: UInt32) -> Color {
        Color(.sRGB, red: Double(value >> 16) / 255,
              green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255)
    }
    static let base = rgb(0x121c1a)
    static let side = rgb(0x1b2825)
    static let raised = rgb(0x2d3b37)
    static let text = rgb(0xf8eaca)
    static let line = text.opacity(0.13)
    static let muted = rgb(0xbabfb3)
    static let mint = rgb(0xb8efd5)
    static let amber = rgb(0xffb965)
    static let coral = rgb(0xff9a87)
    static let blue = rgb(0x9ed6df)
}

extension LinkRow.State {
    var tint: Color {
        switch self {
        case .unique: return Ink.blue
        case .check: return Ink.amber
        case .missing: return Ink.coral
        case .picked: return Ink.mint
        }
    }
    var glyph: String {
        switch self {
        case .unique: return "magnifyingglass"
        case .check: return "arrow.triangle.branch"
        case .missing: return "minus.circle"
        case .picked: return "checkmark.circle.fill"
        }
    }
}

struct ActionStyle: ButtonStyle {
    var primary = false
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 12, weight: .semibold))
            .foregroundStyle(primary ? Ink.base : Ink.text)
            .padding(.horizontal, 12).frame(height: 32)
            .background(primary ? Ink.amber : Ink.raised, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(primary ? .clear : Ink.line))
            .contentShape(Rectangle()).opacity(!enabled ? 0.40 : configuration.isPressed ? 0.73 : 1)
    }
}

struct Kicker: View {
    let title: String
    init(_ title: String) { self.title = title }
    var body: some View {
        Text(title.uppercased()).font(.system(size: 10, weight: .bold)).tracking(1.15)
            .foregroundStyle(Ink.muted)
    }
}

// LaunchServices reçoit uniquement l’URL de la page intégrée, jamais les
// documents, dossiers ou choix de la session native.
extension Workspace {
    func openLibraryInBrowser() {
        let problem = "Impossible d’ouvrir la bibliothèque. Ouvre la page HTML portable de Raccord dans un navigateur récent et choisis Bibliothèque."
        let desktop = NSWorkspace.shared
        // Le schéma sert à identifier le navigateur par défaut, sans navigation.
        guard let page = Bundle.main.url(forResource: "Bibliotheque", withExtension: "html"),
              page.isFileURL,
              let scheme = URL(string: "https:"),
              let browser = desktop.urlForApplication(toOpen: scheme) else {
            failure = problem
            return
        }
        desktop.open([page], withApplicationAt: browser, configuration: NSWorkspace.OpenConfiguration()) { _, error in
            if error != nil {
                Task { @MainActor in self.failure = problem }
            }
        }
    }
}

struct SidePanel: View {
    @ObservedObject var model: Workspace

    @ViewBuilder func source(folder: Bool) -> some View {
        let label = folder ? model.location : model.project
        let amount = folder ? model.inventoryCount : model.referenceCount
        let caption = folder ? "fichier" : "référence"
        let available = !folder || (!model.demo && !model.project.isEmpty)
        let primary = !folder ? (model.demo || label.isEmpty) : (available && label.isEmpty)
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 8) {
                Text(folder ? "2" : "1").font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(primary ? Ink.base : Ink.muted).frame(width: 20, height: 20)
                    .background(primary ? Ink.mint : Ink.raised, in: Circle())
                Text(folder ? "Dossier de médias" : "Projet ou liste").font(.system(size: 14, weight: .semibold))
            }
            if label.isEmpty {
                Text(folder ? "Choisis le nouveau dossier, avec ses sous-dossiers." :
                    "Live 12 (.als), REAPER (.rpp ou .rpp-bak), Final Cut Pro (.fcpxml) ou texte (.txt).")
                    .font(.system(size: 12)).foregroundStyle(Ink.muted).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                HStack(spacing: 9) {
                    Image(systemName: folder ? "folder.fill" : "doc.text.fill")
                        .font(.system(size: 17)).foregroundStyle(folder ? Ink.amber : Ink.blue)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(verbatim: label).font(.system(size: 12, weight: .medium))
                            .lineLimit(1).truncationMode(.middle).help(label)
                        Text("\(amount) \(caption)\(amount > 1 ? "s" : "")")
                            .font(.system(size: 11)).foregroundStyle(Ink.muted)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            Button { model.load(folder: folder) } label: {
                Label(folder ? "Choisir un dossier…" : "Choisir un fichier…",
                      systemImage: folder ? "folder" : "doc.badge.plus")
                    .frame(maxWidth: .infinity)
            }.buttonStyle(ActionStyle(primary: primary)).disabled(!available)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                if let path = Bundle.main.path(forResource: "Raccord", ofType: "icns"),
                   let icon = NSImage(contentsOfFile: path) {
                    Image(nsImage: icon).resizable().frame(width: 44, height: 44)
                } else {
                    Image(systemName: "link").font(.system(size: 25, weight: .heavy))
                        .foregroundStyle(Ink.mint).frame(width: 44, height: 44).background(Ink.raised, in: RoundedRectangle(cornerRadius: 10))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Raccord").font(.custom("Georgia-BoldItalic", size: 25))
                    Text("Médias  ·  1.4.0 β").font(.system(size: 12)).foregroundStyle(Ink.muted)
                }
            }.padding(.bottom, 16)
            Button { model.libraryVisible = true } label: {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 7) {
                        Label("Bibliothèque", systemImage: "books.vertical")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        Image(systemName: "arrow.left")
                    }.foregroundStyle(Ink.mint)
                    Text("Projets, doublons et sauvegardes")
                        .font(.system(size: 11)).foregroundStyle(Ink.text)
                }
                .padding(11).background(Ink.mint.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Ink.mint.opacity(0.25)))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Retrouver la bibliothèque sans perdre les choix du projet unique")
            .accessibilityHint("Revient à la bibliothèque dans cette fenêtre")
            .padding(.bottom, 18)
            source(folder: false)
            Divider().padding(.vertical, 14)
            source(folder: true)
            Spacer(minLength: 10)
            VStack(alignment: .leading, spacing: 9) {
                Label(model.demo ? "Démonstration" : "Essayer un exemple", systemImage: "play.square.stack")
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.amber)
                if model.demo {
                    Text(model.reaper ? "Sélectionne Ambiance.wav puis clique sur Comparer." :
                         "Les chemins sont fictifs. Ouvre ton projet ou essaie REAPER.")
                        .font(.system(size: 12)).lineSpacing(2).fixedSize(horizontal: false, vertical: true)
                }
                if !model.demo || !model.reaper {
                    Button { model.showReaperDemo() } label: {
                        Label("Essayer REAPER", systemImage: "waveform").frame(maxWidth: .infinity)
                    }.buttonStyle(ActionStyle()).help("Charger la démo REAPER en mémoire et remplacer la session")
                }
                if !model.demo || model.reaper {
                    Button { model.reset(example: true) } label: {
                        Label("Essayer Live 12", systemImage: "pianokeys").frame(maxWidth: .infinity)
                    }.buttonStyle(ActionStyle()).help("Charger la démo Ableton en mémoire et remplacer la session")
                }
            }.padding(13).background(Ink.amber.opacity(0.075), in: RoundedRectangle(cornerRadius: 10))
            Divider().padding(.vertical, 15)
            Label("Local · Lecture seule", systemImage: "lock.fill")
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(Ink.mint)
        }.padding(20).frame(width: 254).frame(maxHeight: .infinity).background(Ink.side)
    }
}

struct MediaLine: View {
    let row: LinkRow
    let state: LinkRow.State
    let choice: String?
    let selected: Bool

    private var media: (String, Color) {
        switch (row.name as NSString).pathExtension.lowercased() {
        case "wav", "aiff", "aif", "flac", "m4a", "aac", "mp3", "ogg", "caf": return ("waveform", Ink.mint)
        case "mov", "mp4", "mxf", "mkv", "webm", "avi", "m4v", "braw": return ("film", Ink.blue)
        case "png", "jpg", "jpeg", "tiff", "heic", "exr", "psd": return ("photo", Ink.amber)
        default: return ("doc", Ink.muted)
        }
    }
    var detail: String {
        if let choice { return choice }
        switch state {
        case .unique: return row.candidates[0]
        case .check: return row.candidates.count == 1 ? "Nom réutilisé dans le projet" : "\(row.candidates.count) emplacements possibles"
        default: return "Aucune correspondance"
        }
    }
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: media.0).frame(width: 28, height: 28)
                    .foregroundStyle(media.1).background(media.1.opacity(0.10), in: RoundedRectangle(cornerRadius: 6))
                Text(verbatim: row.name).fontWeight(.medium).truncationMode(.middle)
            }.frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: detail).font(.system(size: 12)).truncationMode(.middle)
                .foregroundStyle(Ink.muted).frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                Image(systemName: state.glyph)
                Text(state.rawValue)
            }.font(.system(size: 12, weight: .medium)).foregroundStyle(state.tint)
                .frame(width: 118, alignment: .leading)
        }.lineLimit(1).padding(.horizontal, 12).frame(height: 45)
            .background(selected ? Ink.mint.opacity(0.115) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? Ink.mint.opacity(0.40) : .clear))
            .contentShape(Rectangle())
    }
}

struct TrackUsage: View {
    let text: String
    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "waveform").accessibilityHidden(true)
            Text(verbatim: text).lineLimit(1).truncationMode(.middle).help(text)
        }.font(.system(size: 12, weight: .medium)).foregroundStyle(Ink.blue)
    }
}

struct Comparison: View {
    @ObservedObject var model: Workspace
    let row: LinkRow
    @ViewBuilder func path(_ title: String, _ path: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Text(title).foregroundStyle(Ink.muted).frame(width: 86, alignment: .leading)
            Text(verbatim: path).foregroundStyle(color).font(.system(size: 12, design: .monospaced))
                .lineLimit(1).truncationMode(.middle).textSelection(.enabled).help(path)
            Spacer(minLength: 0)
        }
    }
    var body: some View {
        let choice = model.review.chosen[row.id]
        let conflict = model.candidate.map { model.review.inUse($0, except: row.id) } ?? false
        VStack(alignment: .leading, spacing: 10) {
            if let usage = model.activeUsage { TrackUsage(text: usage) }
            path("Origine", row.original, color: Ink.text)
            if let candidate = model.candidate {
                path("Destination", model.location + "/" + candidate, color: Ink.mint)
            } else {
                path("Destination", row.candidates.isEmpty ? "Introuvable dans les fichiers examinés" :
                        "Vérifie les emplacements avant de retenir un lien", color: row.candidates.isEmpty ? Ink.coral : Ink.amber)
            }
            HStack(spacing: 8) {
                if row.state == .check {
                    Button { model.message = .candidates } label: {
                        Label("Comparer (\(row.candidates.count))", systemImage: "rectangle.stack")
                    }.buttonStyle(ActionStyle(primary: model.candidate == nil))
                }
                if model.candidate != nil && !model.demo {
                    Button { model.reveal() } label: {
                        Label("Voir dans le Finder", systemImage: "folder")
                    }.buttonStyle(ActionStyle())
                }
                Spacer(minLength: 0)
                if choice != nil && choice == model.candidate {
                    Button("Retirer mon choix") { model.choose(nil) }.buttonStyle(ActionStyle())
                } else if let value = model.candidate {
                    Button(conflict ? "Déjà retenu ailleurs" : (choice == nil ? "Retenir ce lien" : "Remplacer mon choix")) { model.choose(value) }
                        .buttonStyle(ActionStyle(primary: true)).disabled(conflict)
                } else if row.candidates.isEmpty && !model.demo {
                    Button("Changer de dossier…") { model.load(folder: true) }.buttonStyle(ActionStyle())
                }
            }.frame(height: 32)
        }.font(.system(size: 12)).padding(16).background(Ink.side, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct Dashboard: View {
    @ObservedObject var model: Workspace
    @StateObject private var local = LocalPanel()
    // ImageRenderer cannot render a native text field or lazy scrolling viewport.
    var still = false

    var lines: some View {
        ForEach(model.visible) { row in
            Button { model.selected = row.id } label: {
                MediaLine(row: row, state: model.review.status(row),
                          choice: model.review.chosen[row.id], selected: model.selected == row.id)
            }.buttonStyle(.plain).id(row.id)
        }
    }

    func tab(_ name: String, _ amount: Int, _ state: LinkRow.State?) -> some View {
        let active = model.filter == state
        let color = state?.tint ?? Ink.mint
        return Button { model.filter = state } label: {
            HStack(spacing: 5) {
                Text(name)
                Text("\(amount)").fontWeight(.bold).monospacedDigit().foregroundStyle(color)
            }.font(.system(size: 12, weight: .medium)).lineLimit(1)
               .foregroundStyle(active ? Ink.text : Ink.muted)
               .padding(.horizontal, 10).frame(height: 30)
               .background(active ? color.opacity(0.13) : Color.clear, in: Capsule())
               .overlay(Capsule().stroke(active ? color.opacity(0.45) : Ink.line))
               .contentShape(Capsule())
        }.buttonStyle(.plain)
    }

    var table: some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                tab("Tous", model.review.rows.count, nil)
                ForEach(LinkRow.State.allCases, id: \.self) { state in
                    tab(state.rawValue, model.review.count(state), state)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 12) {
                Kicker("Média").frame(maxWidth: .infinity, alignment: .leading)
                Kicker("Dans le dossier").frame(maxWidth: .infinity, alignment: .leading)
                Kicker("Résultat").frame(width: 118, alignment: .leading)
            }.padding(.horizontal, 12).padding(.top, 5)
            if model.visible.isEmpty {
                VStack(spacing: 14) {
                    Text("Aucun média pour ce filtre.").foregroundStyle(Ink.muted)
                    Button("Afficher tout") { model.query = ""; model.filter = nil }.buttonStyle(ActionStyle())
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if still {
                VStack(spacing: 2) { lines }.padding(.trailing, 3)
                    .frame(maxHeight: .infinity, alignment: .top)
            } else {
                ScrollViewReader { reader in
                    ScrollView {
                        LazyVStack(spacing: 2) { lines }.padding(.trailing, 3)
                    }.onChange(of: model.visible.first?.id) { _, id in
                        if let id { reader.scrollTo(id, anchor: .top) }
                    }
                }
            }
            if let row = model.active { Comparison(model: model, row: row) }
        }
    }

    var subtitle: String {
        if model.reaper {
            return model.demo ? "REAPER  ·  Exemple fictif" : "REAPER  ·  Lecture seule du projet"
        }
        if model.demo { return "Ableton Live 12  ·  Exemple fictif" }
        if model.ableton { return "Live 12  ·  Lecture ALS expérimentale, sans modification du set" }
        return "Vérification par nom, sans lecture des médias"
    }

    var header: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Liens des médias").font(.system(size: 25, weight: .bold, design: .rounded))
                Text(subtitle)
                    .font(.system(size: 12)).foregroundStyle(Ink.muted).lineLimit(1)
            }
            Spacer()
            Button { model.message = .local } label: {
                Label("Modèle local", systemImage: "cpu")
            }.buttonStyle(ActionStyle()).help("Choisir un modèle dans LM Studio ou Ollama")
            Button { model.reset(example: false) } label: {
                Label("Effacer", systemImage: "xmark.circle")
            }.buttonStyle(ActionStyle()).help("Vider la session en mémoire, sans toucher aux fichiers")
            Button { model.message = .help } label: {
                Image(systemName: "questionmark.circle").font(.system(size: 16))
            }.buttonStyle(ActionStyle()).accessibilityLabel("Mode d’emploi").help("Mode d’emploi et confidentialité")
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            SidePanel(model: model)
            Rectangle().fill(Ink.line).frame(width: 1)
            VStack(alignment: .leading, spacing: 16) {
                header
                if !model.review.rows.isEmpty {
                    HStack(spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(Ink.muted)
                            if still {
                                Text(model.reaper ? "Rechercher un média ou une piste REAPER" : "Rechercher dans les références").foregroundStyle(Ink.muted)
                                Spacer()
                            } else {
                                TextField(model.reaper ? "Rechercher un média ou une piste REAPER" : "Rechercher dans les références", text: $model.query).textFieldStyle(.plain)
                            }
                            if !model.query.isEmpty {
                                Button { model.query = "" } label: { Image(systemName: "xmark.circle.fill") }
                                    .buttonStyle(.plain).accessibilityLabel("Effacer la recherche")
                            }
                        }.padding(.horizontal, 12).frame(height: 33)
                            .background(Ink.side, in: RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Ink.line))
                        Button { model.message = .summary } label: {
                            Label("Bilan", systemImage: "list.bullet.rectangle")
                        }.buttonStyle(ActionStyle())
                    }
                    table
                } else {
                    let first = model.project.isEmpty
                    VStack(spacing: 15) {
                        Image(systemName: first ? "doc.text.magnifyingglass" : "folder.badge.questionmark")
                            .font(.system(size: 43)).foregroundStyle(Ink.mint)
                        Text(first ? "Retrouve les médias de ton projet" : "Où sont tes médias maintenant ?")
                            .font(.system(size: 21, weight: .semibold, design: .rounded))
                        Text(first ? "Ouvre un fichier de références puis choisis le nouveau dossier de médias."
                                   : "\(model.referenceCount) référence(s) lue(s). La recherche restera dans le dossier que tu choisiras.")
                            .foregroundStyle(Ink.muted).frame(maxWidth: 350).multilineTextAlignment(.center)
                        Button(first ? "Choisir un fichier…" : "Choisir un dossier…") { model.load(folder: !first) }
                            .buttonStyle(ActionStyle(primary: true))
                    }.frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                if !still && !model.libraryVisible && SignalTube.page != nil {
                    HStack(spacing: 16) {
                        Label("Vérifie chaque prise dans ton logiciel.", systemImage: "info.circle")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        SignalTube(model: model)
                            .frame(width: 250, height: 65)
                            .allowsHitTesting(false).accessibilityHidden(true)
                        Text("Les choix restent en mémoire et ne modifient pas le projet.")
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }.foregroundStyle(Ink.muted).font(.system(size: 11)).lineSpacing(2)
                } else if !model.review.rows.isEmpty {
                    Label("Vérifie chaque prise dans ton logiciel. Les choix restent en mémoire et ne modifient pas le projet.", systemImage: "info.circle")
                        .foregroundStyle(Ink.muted).font(.system(size: 11)).lineLimit(2)
                }
            }.padding(22).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }.background(Ink.base).foregroundStyle(Ink.text).tint(Ink.mint)
        .disabled(model.operation != nil)
        .overlay {
            if let activity = model.operation {
                ZStack {
                    Color.black.opacity(0.6)
                    VStack(spacing: 16) {
                        ProgressView().controlSize(.small)
                        Text(activity).foregroundStyle(Ink.text)
                        Button("Annuler") { model.stop() }.buttonStyle(ActionStyle())
                    }.padding(30).background(Ink.raised, in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
        .sheet(item: $model.message, onDismiss: { local.dismiss() }) { page in
            DetailSheet(model: model, page: page, local: local)
        }
        .onChange(of: model.sessionID) { _, _ in local.reset() }
        .onDisappear { local.reset() }
        .alert("Lecture interrompue", isPresented: Binding(get: { model.failure != nil },
                set: { if !$0 { model.failure = nil } })) {
            Button("Fermer") { model.failure = nil }
        } message: { Text(model.failure ?? "") }
        .preferredColorScheme(.dark)
    }
}

final class SheetOptions: ObservableObject {
    @Published var advice = false
    @Published var privateDetails = false
    @Published var search = ""
}

struct DetailSheet: View {
    @ObservedObject var model: Workspace
    let page: Workspace.Page
    let local: LocalPanel
    var still = false
    var wide: Bool { page == .candidates && model.comparison != nil }
    var title: String {
        switch page {
        case .help: return "Mode d’emploi"
        case .summary: return "Bilan de la recherche"
        case .candidates: return "Comparer les emplacements"
        case .local: return "Modèle local"
        }
    }
    @StateObject private var options = SheetOptions()
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(title)
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                Spacer()
                Button("Fermer") { model.message = nil }.keyboardShortcut(.cancelAction).buttonStyle(ActionStyle())
            }
            Divider()
            switch page {
            case .summary:
                Toggle("Inclure les noms et chemins privés", isOn: $options.privateDetails)
                Text("Le bilan porte sur toutes les références. Tu peux sélectionner le texte. Évite de partager des chemins personnels.")
                    .foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                ScrollView {
                    Text(verbatim: model.review.report(details: options.privateDetails))
                        .font(.system(size: 12, design: .monospaced)).textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
                }.background(Ink.side, in: RoundedRectangle(cornerRadius: 12))
            case .local:
                ModelView(panel: local, options: options, brief: nil, still: still)
            case .candidates:
                if let row = model.active {
                    HStack(alignment: .top, spacing: 18) {
                        VStack(alignment: .leading, spacing: 11) {
                            Kicker("Référence du projet")
                            if let usage = model.activeUsage { TrackUsage(text: usage) }
                            Text(verbatim: row.original).textSelection(.enabled).lineLimit(3).truncationMode(.middle)
                            if let priority = model.priority {
                                priorityCard(priority)
                            }
                            if still {
                                Text("Filtrer par sous-dossier").foregroundStyle(Ink.muted)
                                    .padding(8).frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Ink.side, in: RoundedRectangle(cornerRadius: 7))
                            } else {
                                TextField("Filtrer par sous-dossier", text: $options.search).textFieldStyle(.roundedBorder)
                            }
                            if let first = model.priority?.index, !options.search.isEmpty,
                               !model.choices[first].localizedCaseInsensitiveContains(options.search) {
                                Button("Priorité masquée par le filtre · Tout afficher") { options.search = "" }
                                    .buttonStyle(.plain).foregroundStyle(Ink.blue).font(.system(size: 12))
                            }
                            if still {
                                VStack(spacing: 7) { entries(row) }
                                Spacer()
                            } else {
                                ScrollView { LazyVStack(spacing: 7) { entries(row) } }
                            }
                            if !wide {
                                Text("L’IA peut expliquer les contrôles pour 2 à 24 fichiers.")
                                    .foregroundStyle(Ink.amber)
                            }
                            Text("Vérifie la prise dans ton logiciel avant de confirmer ton choix.")
                                .font(.system(size: 12)).foregroundStyle(Ink.muted).lineSpacing(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        if let brief = model.comparison {
                            ModelView(panel: local, options: options, brief: brief, still: still)
                                .frame(width: 374)
                        }
                    }
                }
            case .help:
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        instruction("Bibliothèque · Plusieurs projets", "La bibliothèque s’ouvre dans cette fenêtre. Choisis les projets et les dossiers à comparer. La recherche de doublons et la vérification des copies peuvent lire le contenu des fichiers choisis. Tu peux revenir au projet unique sans perdre ta sélection. Si le sélecteur de dossiers ne fonctionne pas, utilise Fichier > Ouvrir la bibliothèque dans le navigateur pour démarrer une session séparée.")
                        instruction("1   Lire les références", "Choisis un set Ableton Live 12 (.als), un projet REAPER (.rpp ou .rpp-bak), un export Final Cut Pro (.fcpxml) ou une liste de chemins (.txt, un par ligne). Limites de 8 Mio et 5 000 références distinctes.")
                        instruction("REAPER · Projet et sauvegarde", "Clique sur Essayer REAPER puis sur Comparer pour découvrir le kit intégré. Avec ton projet, choisis le fichier .rpp ou sa sauvegarde .rpp-bak puis le dossier des médias. Recherche la première piste par son nom ou avec « Piste 2 ». P1 et P2 désignent les fichiers proposés. Le contexte des pistes reste à l’écran, hors du bilan et des demandes au modèle. Vérifie la prise et rétablis le lien dans REAPER.")
                        instruction("Ableton Live 12 · Expérimental", "La lecture cible les références de médias du set et peut être incomplète. Les clips MIDI sans média, les plug-ins et les presets ne sont pas inventoriés. Vérifie les emplacements puis effectue la reconnexion dans Live.")
                        instruction("2   Rechercher sur un disque", "Indique un dossier local précis. Raccord recense les noms dans ses sous-dossiers, sans lire les médias. Il écarte les liens, fichiers masqués, paquets et emplacements cloud reconnus. Limites de 50 000 entrées et 32 niveaux.")
                        instruction("3   Vérifier chaque prise", "La comparaison respecte la casse et l’extension. Un nom unique reste à vérifier. Pour les doublons, compare les sous-dossiers. Le Finder peut te montrer le fichier choisi hors démonstration.")
                        instruction("4   Reprendre le montage", "Retenir un lien marque ton choix dans le bilan. Recopie les emplacements utiles dans ton logiciel de montage. Raccord ne réécrit jamais le projet.")
                        instruction("Priorité calculée par Raccord", "Raccord compte les dossiers communs en remontant depuis le parent. Il écarte les fichiers déjà retenus ailleurs. Il indique une priorité seulement si un fichier disponible dépasse tous les autres avec au moins un dossier commun. À égalité ou sans indice, il affiche Indéterminé.")
                        instruction("Avertissement et contrôles", "Raccord affiche son avertissement même sans IA. Pour 2 à 24 fichiers, tu peux demander à un modèle local de t’expliquer les contrôles à faire dans ton logiciel. Sélectionne un modèle chargé dans LM Studio ou Ollama et clique sur Expliquer les contrôles. Le conseil peut être erroné et ne modifie ni la priorité ni ta sélection.")
                        instruction("Vie privée", "Sans compte ni historique enregistré par Raccord. L’assistant communique uniquement sur demande avec le serveur local choisi. Vérifie que le serveur ne redirige pas vers le cloud. Il peut conserver des journaux. Effacer réinitialise la session. Les sélecteurs et le Finder sont gérés par macOS.")
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }.padding(24).frame(width: wide ? 872 : 600, height: wide ? 570 : 500, alignment: .topLeading)
            .background(Ink.base).foregroundStyle(Ink.text).tint(Ink.mint).preferredColorScheme(.dark)
    }

    func priorityCard(_ priority: ComparisonBrief.Result) -> some View {
        let accent = priority.index == nil ? Ink.amber : Ink.blue
        return VStack(alignment: .leading, spacing: 6) {
            Kicker("Priorité de Raccord")
            Label(priority.title, systemImage: priority.index == nil ? "equal.circle" : "scope")
                .font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(accent)
            Text(priority.detail).font(.system(size: 12)).foregroundStyle(Ink.text)
                .lineSpacing(2).fixedSize(horizontal: false, vertical: true)
            Divider()
            Label("Avertissement de Raccord", systemImage: "exclamationmark.triangle")
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(Ink.amber)
            Text(verbatim: priority.warning).font(.system(size: 12))
                .lineSpacing(2).fixedSize(horizontal: false, vertical: true)
        }.padding(13).frame(maxWidth: .infinity, alignment: .leading)
            .background(accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(accent.opacity(0.32)))
            .accessibilityElement(children: .combine)
    }

    @ViewBuilder func entries(_ row: LinkRow) -> some View {
        let indices = model.choices.indices.filter {
            options.search.isEmpty || model.choices[$0].localizedCaseInsensitiveContains(options.search)
        }
        if indices.isEmpty { Text("Aucun fichier avec ce filtre.").foregroundStyle(Ink.muted) }
        ForEach(indices, id: \.self) { number in
            let path = model.choices[number]
            let taken = model.review.inUse(path, except: row.id)
            let first = number == model.priority?.index
            Button {
                model.candidate = path
                model.message = nil
            } label: {
                HStack {
                    Image(systemName: path == model.candidate ? "checkmark.circle.fill" : "folder")
                        .foregroundStyle(Ink.mint)
                    Text("P\(number + 1)").font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Ink.muted)
                    Text(verbatim: path).multilineTextAlignment(.leading).lineLimit(4).truncationMode(.middle).help(path)
                    Spacer()
                    if taken { Text("Déjà retenu").foregroundStyle(Ink.amber) }
                    if first {
                        Text("À vérifier").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Ink.blue).fixedSize()
                    }
                }.padding(12).background(Ink.raised, in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(first ? Ink.blue.opacity(0.5) : .clear))
            }.buttonStyle(.plain).disabled(taken)
        }
    }

    func instruction(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).fontWeight(.semibold).foregroundStyle(Ink.mint)
            Text(body).foregroundStyle(Ink.muted).lineSpacing(2).fixedSize(horizontal: false, vertical: true)
        }
    }
}
