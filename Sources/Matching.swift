import Foundation

/// A proposal is never a statement about the contents of a file.
/// Only the paths supplied by the caller participate in the comparison.
struct LinkRow: Identifiable {
    let id: Int
    let original: String
    let name: String
    let candidates: [String]
    let repeatedReference: Bool

    enum State: String, CaseIterable {
        case unique = "Nom unique"
        case check = "À départager"
        case missing = "Absent"
        case picked = "Retenu"
    }

    var state: State {
        if candidates.isEmpty { return .missing }
        return candidates.count == 1 && !repeatedReference ? .unique : .check
    }

    static func components(_ reference: String) -> [Substring] {
        reference.split(whereSeparator: { $0 == "/" || $0 == "\\" })
    }

    var parentFolders: [Substring] {
        Array(Self.components(original).dropLast().reversed().prefix(32))
    }
    static func sharedParents(_ before: [Substring], with path: String) -> Int {
        var count = 0
        // L’inventaire est POSIX. Une barre oblique inverse peut y appartenir au nom.
        for (a, b) in zip(before, path.split(separator: "/").dropLast().reversed()) {
            guard a == b, a != ".", a != ".." else { break }
            count += 1
        }
        return count
    }

    // Le même calcul sert au tri et à la priorité. L'ordre des égalités
    // sert seulement à l'affichage, jamais à proposer un vainqueur.
    func ranked() -> [String] { ordered().map { $0.path } }

    func ordered() -> [(path: String, score: Int)] {
        let folders = parentFolders
        var ranked = [(position: Int, score: Int)]()
        for (i, path) in candidates.enumerated() {
            ranked.append((i, Self.sharedParents(folders, with: path)))
        }
        ranked.sort { left, right in
            if left.score == right.score { return left.position < right.position }
            return left.score > right.score
        }
        return ranked.map { (candidates[$0.position], $0.score) }
    }
}

enum Matcher {
    /// Preserve case: some media disks allow distinct shots called A.mov and a.mov.
    static func rows(references: [String], inventory: [String]) -> [LinkRow] {
        var index: [String: [String]] = [:]
        for path in inventory.sorted() {
            if let name = path.split(separator: "/").last {
                index[String(name), default: []].append(path)
            }
        }
        let names = references.map { LinkRow.components($0).last.map(String.init) ?? "" }
        var counts: [String: Int] = [:]
        for name in names { counts[name, default: 0] += 1 }
        return references.enumerated().map { id, original in
            let name = names[id]
            return LinkRow(id: id, original: original, name: name,
                           candidates: index[name] ?? [], repeatedReference: (counts[name] ?? 0) > 1)
        }
    }
}

struct Review {
    let rows: [LinkRow]
    private(set) var chosen: [Int: String] = [:]
    private var owners: [String: Int] = [:]

    init(rows: [LinkRow] = []) { self.rows = rows }

    func status(_ row: LinkRow) -> LinkRow.State {
        chosen[row.id] == nil ? row.state : .picked
    }

    func inUse(_ path: String, except id: Int) -> Bool {
        guard let owner = owners[path] else { return false }
        return owner != id
    }

    @discardableResult
    mutating func choose(_ candidate: String?, for id: Int) -> Bool {
        guard rows.indices.contains(id), rows[id].id == id else { return false }
        if let path = candidate {
            guard rows[id].candidates.contains(path), !inUse(path, except: id) else { return false }
        }
        if let previous = chosen[id] { owners[previous] = nil }
        chosen[id] = candidate
        if let path = candidate { owners[path] = id }
        return true
    }

    func matching(_ state: LinkRow.State?, _ search: String) -> [LinkRow] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return rows.filter {
            (state == nil || status($0) == state) &&
            (term.isEmpty || $0.original.localizedCaseInsensitiveContains(term))
        }
    }

    func count(_ state: LinkRow.State) -> Int {
        rows.reduce(0) { count, row in count + (status(row) == state ? 1 : 0) }
    }

    // The default report contains only counts, never names, roots or paths.
    func report(details: Bool = false) -> String {
        var lines = ["Raccord · Bilan de la recherche", "Médias examinés   \(rows.count)"]
        for state in LinkRow.State.allCases {
            lines.append("\(state.rawValue)   \(count(state))")
        }
        lines.append("\nAucun projet ni média modifié.")
        if details {
            lines.append("\nChemins de destination relatifs au dossier choisi.")
            for row in rows {
                lines.append("\n\(status(row).rawValue)  ·  \(row.original)")
                if let path = chosen[row.id] { lines.append("    Choix   \(path)") }
                else if row.state == .unique { lines.append("    Fichier possible   \(row.candidates[0])") }
                else if row.state == .check { lines.append("    \(row.candidates.count) possibilité(s) à vérifier") }
            }
        }
        return lines.joined(separator: "\n")
    }
}

enum Example {
    static let source = "Les heures bleues.als"
    static let folder = "Disque audio"
    static let references = [
        "/Volumes/Ancien/Samples/Recorded/Voix 01.wav",
        "/Volumes/Ancien/Sons/Port au matin.wav",
        "/Volumes/Ancien/Samples/Imported/Clavier.aif",
        "/Volumes/Ancien/Musique/Thème piano.aif",
        "/Volumes/Ancien/Samples/Imported/Respiration.wav",
        "/Volumes/Ancien/Voix/Interview 02.wav",
        "/Volumes/Ancien/Samples/Recorded/Grain.wav",
        "/Volumes/Ancien/Musique/Version courte.wav"
    ]
    static let files = [
        "Samples/Recorded/Voix 01.wav", "Son direct/Port au matin.wav", "Archives/Port au matin.wav",
        "Samples/Imported/Clavier.aif", "Mix/Thème piano.aif",
        "Voix/Interview 02.wav", "Mix/Interview 02.wav", "Textures/Grain.wav",
        "Mix/Version courte.wav"
    ]
    static func review() -> Review {
        Review(rows: Matcher.rows(references: references, inventory: files))
    }
}
