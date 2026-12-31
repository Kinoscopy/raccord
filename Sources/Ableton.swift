import Foundation
import zlib

/// Lit un Live Set en mémoire. Aucune référence extraite n’est ouverte ni résolue.
enum AbletonReader {
    private static let maximumInput = 8 * 1024 * 1024
    private static let maximumXML = 64 * 1024 * 1024

    private enum Failure: LocalizedError {
        case size, gzip, xml, limit, empty
        var errorDescription: String? {
            switch self {
            case .size: return "Le Live Set dépasse 8 Mio en entrée ou 64 Mio après décompression."
            case .gzip: return "Le Live Set est incomplet ou sa compression gzip est invalide."
            case .xml: return "Le XML du Live Set est incomplet, incompatible ou contient une déclaration interdite."
            case .limit: return "Le Live Set est trop complexe ou dépasse 5 000 références distinctes."
            case .empty: return "Aucune référence audio ou vidéo locale reconnue dans ce Live Set."
            }
        }
    }

    static func read(data: Data) throws -> [String] {
        try Task.checkCancellation()
        guard data.count <= maximumInput else { throw Failure.size }
        let xml = data.starts(with: [0x1f, 0x8b]) ? try expand(data) : data
        try Task.checkCancellation()
        try validate(xml)
        let parser = XMLParser(data: xml)
        let visitor = Visitor()
        parser.delegate = visitor
        parser.shouldResolveExternalEntities = false
        parser.externalEntityResolvingPolicy = .never
        let valid = parser.parse()
        try Task.checkCancellation()
        if let failure = visitor.failure { throw failure }
        guard valid, parser.parserError == nil, visitor.hasSet, visitor.stack.isEmpty else {
            throw Failure.xml
        }
        guard !visitor.paths.isEmpty else { throw Failure.empty }
        return visitor.paths
    }

    // Un seul membre gzip. La fin de flux valide également la taille et le CRC.
    private static func expand(_ input: Data) throws -> Data {
        var stream = z_stream()
        guard inflateInit2_(&stream, 15 + 16, ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size)) == Z_OK
            else { throw Failure.gzip }
        defer { inflateEnd(&stream) }
        var result = Data()
        var chunk = [UInt8](repeating: 0, count: 65536)
        try input.withUnsafeBytes { bytes in
            stream.next_in = UnsafeMutablePointer(mutating: bytes.bindMemory(to: Bytef.self).baseAddress)
            stream.avail_in = uInt(input.count)
            try chunk.withUnsafeMutableBufferPointer { output in
                guard let base = output.baseAddress else { throw Failure.gzip }
                while true {
                    try Task.checkCancellation()
                    stream.next_out = base
                    stream.avail_out = uInt(output.count)
                    let before = stream.avail_in
                    let status = inflate(&stream, Z_NO_FLUSH)
                    let produced = output.count - Int(stream.avail_out)
                    guard result.count + produced <= maximumXML else { throw Failure.size }
                    result.append(base, count: produced)
                    if status == Z_STREAM_END {
                        guard stream.avail_in == 0 else { throw Failure.gzip }
                        return
                    }
                    guard status == Z_OK, produced > 0 || stream.avail_in < before else { throw Failure.gzip }
                }
            }
        }
        return result
    }

    private static func validate(_ data: Data) throws {
        guard !data.contains(0), data.range(of: Data("<!DOCTYPE".utf8)) == nil,
              data.range(of: Data("<!ENTITY".utf8)) == nil,
              String(data: data, encoding: .utf8) != nil else { throw Failure.xml }
        // Éviter qu’un encodage alternatif réinterprète les octets déjà vérifiés.
        let start = data.starts(with: [0xef, 0xbb, 0xbf]) ? data.dropFirst(3) : data[...]
        guard start.starts(with: Data("<?xml".utf8)) else { return }
        guard let end = start.prefix(512).range(of: Data("?>".utf8)),
              let header = String(data: start[..<end.lowerBound], encoding: .ascii) else { throw Failure.xml }
        if header.contains("encoding"),
           header.range(of: #"encoding\s*=\s*['"]UTF-8['"]"#,
                        options: [.regularExpression, .caseInsensitive]) == nil {
            throw Failure.xml
        }
    }

    private final class Visitor: NSObject, XMLParserDelegate {
        var stack = [String]()
        var hasSet = false
        var paths = [String]()
        var failure: Failure?
        private var seen = Set<String>()
        private var nodes = 0
        private var fileLevel: Int?
        private var primary: String?
        private var secondary: String?

        private func abort(_ error: Failure, _ parser: XMLParser) {
            failure = error
            parser.abortParsing()
        }

        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?,
                    qualifiedName qName: String?, attributes: [String: String]) {
            if Task.isCancelled { parser.abortParsing(); return }
            nodes += 1
            guard stack.count < 128, nodes <= 1_000_000 else { abort(.limit, parser); return }
            if stack.isEmpty && name != "Ableton" { abort(.xml, parser); return }
            if stack.count == 1 && name == "LiveSet" {
                guard !hasSet else { abort(.xml, parser); return }
                hasSet = true
            }
            stack.append(name)
            guard stack.count >= 4, stack[1] == "LiveSet" else { return }
            if name == "FileRef" && stack[stack.count - 2] == "SampleRef" && fileLevel == nil {
                // Ignorer notamment l’historique des préréglages et les données de plug-ins.
                guard !stack.contains(where: {
                    let tag = $0.lowercased()
                    return tag.contains("preset") || tag.contains("plugin") || tag == "sourcecontext"
                }) else { return }
                fileLevel = stack.count
                primary = nil
                secondary = nil
            } else if fileLevel == stack.count - 1, let value = attributes["Value"] {
                if name == "Path", primary == nil { primary = Self.media(value, absolute: true) }
                if name == "RelativePath", secondary == nil { secondary = Self.media(value, absolute: false) }
            }
        }

        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?,
                    qualifiedName qName: String?) {
            defer { _ = stack.popLast() }
            guard fileLevel == stack.count else { return }
            fileLevel = nil
            guard let path = primary ?? secondary, seen.insert(path).inserted else { return }
            guard paths.count < 5000 else { abort(.limit, parser); return }
            paths.append(path)
        }

        private static let extensions: Set<String> = [
            "wav", "wave", "aif", "aiff", "aifc", "flac", "ogg", "mp3", "m4a", "aac",
            "mov", "mp4", "m4v", "avi", "mpg", "mpeg", "dv"
        ]

        private static func media(_ raw: String, absolute: Bool) -> String? {
            guard raw.utf8.count <= 8192, raw.rangeOfCharacter(from: .controlCharacters) == nil else { return nil }
            var value = raw
            if raw.prefix(5).lowercased() == "file:" {
                guard let url = URLComponents(string: raw),
                      ["", "localhost"].contains(url.host?.lowercased() ?? ""),
                      url.user == nil, url.password == nil, url.port == nil,
                      url.query == nil, url.fragment == nil,
                      let path = url.percentEncodedPath.removingPercentEncoding,
                      path.rangeOfCharacter(from: .controlCharacters) == nil else { return nil }
                value = path
            }
            let portable = value.replacingOccurrences(of: "\\", with: "/")
            let bytes = Array(portable.utf8.prefix(3))
            let windows = bytes.count == 3 && (65...90 ~= bytes[0] || 97...122 ~= bytes[0])
                && bytes[1] == 58 && bytes[2] == 47
            let parts = portable.split(separator: "/", omittingEmptySubsequences: false)
            guard !portable.hasPrefix("//"), !portable.contains("://"),
                  windows || parts.first?.contains(":") == false,
                  absolute == (windows || portable.hasPrefix("/")),
                  let file = parts.last, let dot = file.lastIndex(of: "."), dot != file.startIndex,
                  extensions.contains(file[file.index(after: dot)...].lowercased()) else { return nil }
            return value
        }
    }
}
