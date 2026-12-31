import Foundation

/// Extraction en mémoire. Les références sont de simples chaînes, jamais des URL à ouvrir.
enum ReferenceReader {
    private enum Failure: LocalizedError {
        case size, encoding, format, structure, dtd, count, empty

        var errorDescription: String? {
            switch self {
            case .size: return "Le fichier dépasse la limite de 8 Mio."
            case .encoding: return "Utilisez un document texte encodé en UTF-8."
            case .format: return "Choisis un fichier ALS, RPP, FCPXML ou TXT."
            case .structure: return "Le projet est incomplet ou sa structure est incompatible."
            case .dtd: return "Les définitions XML externes et les entités personnalisées sont refusées."
            case .count: return "Le projet dépasse la limite de 5 000 références distinctes."
            case .empty: return "Aucune référence locale exploitable dans ce document."
            }
        }
    }

    static func read(data: Data, extension fileExtension: String) throws -> [String] {
        guard data.count <= 8 * 1024 * 1024 else { throw Failure.size }
        if fileExtension.lowercased() == "als" {
            return try AbletonReader.read(data: data)
        }
        guard var text = String(data: data, encoding: .utf8) else { throw Failure.encoding }
        if text.hasPrefix("\u{FEFF}") { text.removeFirst() }
        let result = References()
        switch fileExtension.lowercased() {
        case "txt", "rpp":
            let reaper = fileExtension.lowercased() == "rpp"
            var blocks: [Bool] = []
            let padding = CharacterSet(charactersIn: " \t")
            // Découpage par octets pour gérer LF, CR et CRLF sans traiter d'autres contrôles comme des séparateurs.
            let bytes = text.utf8
            var start = bytes.startIndex
            let spaces = CharacterSet(charactersIn: " ")
            while start < bytes.endIndex {
                let end = bytes[start...].firstIndex(where: { $0 == 10 || $0 == 13 }) ?? bytes.endIndex
                let line = bytes[start..<end]
                start = end == bytes.endIndex ? end : bytes.index(after: end)
                if line.isEmpty { continue }
                let row = String(decoding: line, as: UTF8.self)
                if reaper {
                    let token = row.trimmingCharacters(in: padding)
                    if token.hasPrefix("<") {
                        guard blocks.count < 128 else { throw Failure.structure }
                        let tag = token.prefix { $0 != " " && $0 != "\t" }
                        blocks.append(tag == "<SOURCE")
                    } else if token == ">" {
                        guard blocks.popLast() != nil else { throw Failure.structure }
                    } else if blocks.last == true, token.hasPrefix("FILE ") || token.hasPrefix("FILE\t") {
                        let value = String(token.dropFirst(4)).trimmingCharacters(in: padding)
                        if let path = unquote(value, firstFieldOnly: true) { try result.add(path) }
                    }
                } else {
                    let value = row.trimmingCharacters(in: spaces)
                    if let path = unquote(value, firstFieldOnly: false) { try result.add(path) }
                }
            }
            if !blocks.isEmpty { throw Failure.structure }
        case "fcpxml":
            try parseXML(text, result: result)
        default:
            throw Failure.format
        }
        guard !result.values.isEmpty else { throw Failure.empty }
        return result.values
    }

    private static func unquote(_ text: String, firstFieldOnly: Bool) -> String? {
        guard let first = text.first else { return nil }
        guard first == "\"" || first == "'" || first == "`" else {
            return firstFieldOnly ? String(text.prefix { $0 != " " && $0 != "\t" }) : text
        }
        let tail = text.dropFirst()
        guard let close = tail.firstIndex(of: first) else { return nil }
        let rest = tail[tail.index(after: close)...]
        guard rest.isEmpty || (firstFieldOnly && (rest.first == " " || rest.first == "\t")) else { return nil }
        return String(tail[..<close])
    }

    private final class References {
        private var seen = Set<String>()
        private(set) var values = [String]()

        func add(_ raw: String) throws {
            guard raw.utf8.count <= 8192, raw.rangeOfCharacter(from: .controlCharacters) == nil else { return }
            var path = raw
            if raw.prefix(5).lowercased() == "file:" {
                guard let url = URLComponents(string: raw), url.scheme?.lowercased() == "file",
                      ["", "localhost"].contains(url.host?.lowercased() ?? ""),
                      url.user == nil, url.password == nil, url.port == nil,
                      url.query == nil, url.fragment == nil,
                      let decoded = url.percentEncodedPath.removingPercentEncoding else { return }
                path = decoded
                if path.hasPrefix("/"), isDrive(String(path.dropFirst())) { path.removeFirst() }
            }
            let portable = path.replacingOccurrences(of: "\\", with: "/")
            guard !portable.hasPrefix("//"), !portable.hasSuffix("/"),
                  let name = portable.split(separator: "/").last, name != ".", name != "..",
                  path.rangeOfCharacter(from: .controlCharacters) == nil else { return }
            if let head = portable.split(separator: "/", omittingEmptySubsequences: false).first,
               head.contains(":"), !isDrive(portable) { return }
            if seen.insert(path).inserted {
                guard values.count < 5000 else { throw Failure.count }
                values.append(path)
            }
        }

        private func isDrive(_ value: String) -> Bool {
            let start = Array(value.utf8.prefix(3))
            return start.count == 3 && (65...90 ~= start[0] || 97...122 ~= start[0])
                && start[1] == 58 && (start[2] == 92 || start[2] == 47)
        }
    }

    private static func parseXML(_ text: String, result: References) throws {
        // Accepter la simple déclaration Final Cut, sans sous-ensemble ni identifiant externe.
        guard !text.contains("\0"),
              !text.contains("<!ENTITY"),
              !text.replacingOccurrences(of: "<!DOCTYPE fcpxml>", with: "").contains("<!DOCTYPE")
        else { throw Failure.dtd }
        if text.hasPrefix("<?xml"), let end = text.range(of: "?>") {
            let header = text[..<end.lowerBound].lowercased()
            if header.contains("encoding"),
               header.range(of: #"encoding\s*=\s*['"]utf-8['"]"#, options: .regularExpression) == nil {
                throw Failure.encoding
            }
        }
        let xml = XMLParser(data: Data(text.utf8))
        let visitor = XMLReferences(result)
        xml.delegate = visitor
        xml.shouldResolveExternalEntities = false
        xml.externalEntityResolvingPolicy = .never
        let parsed = xml.parse()
        if let failure = visitor.failure { throw failure }
        guard parsed && xml.parserError == nil else { throw Failure.structure }
    }

    private final class XMLReferences: NSObject, XMLParserDelegate {
        private let result: References
        private var elements = [String]()
        var failure: Error?

        init(_ result: References) { self.result = result }

        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?,
                    qualifiedName qName: String?, attributes: [String: String]) {
            guard elements.count < 128, !elements.isEmpty || name == "fcpxml" else {
                failure = Failure.structure
                parser.abortParsing()
                return
            }
            let original = name == "media-rep" && elements.last == "asset"
                && attributes["kind"] == "original-media"
            elements.append(name)
            guard (name == "asset" || original), let source = attributes["src"] else { return }
            do { try result.add(source) }
            catch { failure = error; parser.abortParsing() }
        }

        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?,
                    qualifiedName qName: String?) {
            _ = elements.popLast()
        }
    }
}
