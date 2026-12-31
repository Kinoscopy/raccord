import Foundation
import Darwin

/// L’appelant conserve l’accès à l’URL du sélecteur pendant l’opération.
/// Seule la liste de références est lue. L’inventaire consulte les métadonnées.
enum LocalFiles {
    private struct Failure: LocalizedError {
        var errorDescription: String?
        init(_ text: String) { errorDescription = text }
    }

    private static let unavailable = Failure("Élément inaccessible ou exclu. Choisis un élément local ordinaire, sans alias ni lien symbolique.")
    private static let oversized = Failure("Le fichier de références dépasse la limite de 8 Mio.")
    private static let tooDeep = Failure("Le dossier dépasse 32 niveaux. Choisis un sous-dossier plus précis.")
    private static let maxBytes = 8 * 1024 * 1024
    private static let dirFlags = O_RDONLY | O_CLOEXEC | O_DIRECTORY | O_NOFOLLOW_ANY

    private static func safeName(_ name: String) -> Bool {
        !name.isEmpty && !name.hasPrefix(".") &&
        !name.contains("/") && name.rangeOfCharacter(from: .controlCharacters) == nil
    }

    private static func validateLocation(_ url: URL, folder: Bool) throws {
        guard url.isFileURL, (url.host ?? "").isEmpty || url.host == "localhost",
              url.baseURL == nil, !url.path.contains("\0"),
              !url.pathComponents.contains(".."), !url.pathComponents.contains(".") else {
            throw unavailable
        }
        let path = url.path.lowercased() + "/"
        let parts = path.split(separator: "/")
        if folder && (parts.count < 2 || (parts.count == 2 &&
            ["users", "volumes", "home"].contains(String(parts[0]))) ||
            path == NSHomeDirectory().lowercased() + "/") {
            throw Failure("Choisis un dossier de médias précis, à l’intérieur de ton dossier personnel ou de ton disque.")
        }
        guard !path.contains("/library/cloudstorage/"),
              !path.contains("/library/mobile documents/"),
              !path.hasPrefix("/network/"), !path.hasPrefix("/net/"),
              safeName(url.lastPathComponent) else { throw unavailable }
    }

    private static func metadataOK(_ file: stat, _ url: URL, folder: Bool) -> Bool {
        guard file.st_flags & UInt32(UF_HIDDEN | SF_DATALESS) == 0 else { return false }
        return autoreleasepool {
            if folder && url.deletingLastPathComponent().lastPathComponent.lowercased() == "library"
                && ["cloudstorage", "mobile documents"].contains(url.lastPathComponent.lowercased()) {
                return false
            }
            guard let info = try? url.resourceValues(forKeys: [
                .isAliasFileKey, .isHiddenKey, .isPackageKey, .isUbiquitousItemKey,
                .volumeIsLocalKey, .isVolumeKey
            ]) else { return false }
            return info.volumeIsLocal == true && info.isHidden != true &&
                info.isAliasFile == false && info.isUbiquitousItem != true &&
                (!folder || (info.isPackage == false && info.isVolume != true))
        }
    }

    private static func withRoot<T>(_ root: URL, _ body: (Int32, dev_t) throws -> T) throws -> T {
        try validateLocation(root, folder: true)
        let fd = open(root.path, dirFlags)
        guard fd >= 0 else { throw unavailable }
        defer { close(fd) }
        var attrs = stat()
        guard fstat(fd, &attrs) == 0, metadataOK(attrs, URL(fileURLWithPath: root.path, isDirectory: true), folder: true)
        else { throw unavailable }
        return try body(fd, attrs.st_dev)
    }

    // Les descripteurs de chaque dossier restent ouverts pendant la descente.
    private static func descend<T>(_ fd: Int32, _ name: String, _ expected: stat,
                                   _ body: (Int32) throws -> T) throws -> T {
        let child = openat(fd, name, dirFlags)
        guard child >= 0 else { throw unavailable }
        defer { close(child) }
        var attrs = stat()
        guard fstat(child, &attrs) == 0, attrs.st_dev == expected.st_dev,
              attrs.st_ino == expected.st_ino else { throw unavailable }
        return try body(child)
    }

    static func inventory(at root: URL) throws -> [String] {
        var paths = [String]()
        var count = 0
        try withRoot(root) { fd, device in
            func walk(_ parent: Int32, _ dir: URL, _ prefix: String, _ level: Int) throws {
                try Task.checkCancellation()
                let copy = dup(parent)
                guard copy >= 0 else { throw unavailable }
                guard let stream = fdopendir(copy) else { close(copy); throw unavailable }
                defer { closedir(stream) }
                while true {
                    try Task.checkCancellation()
                    errno = 0
                    guard let entry = readdir(stream) else {
                        if errno != 0 { throw unavailable }
                        break
                    }
                    guard let name = withUnsafePointer(to: &entry.pointee.d_name, {
                        $0.withMemoryRebound(to: CChar.self, capacity: 1024) { String(validatingUTF8: $0) }
                    }), name != ".", name != ".." else { continue }
                    count += 1
                    guard count <= 50_000 else {
                        throw Failure("Ce dossier dépasse 50 000 entrées. Choisis un sous-dossier plus précis.")
                    }
                    var attrs = stat()
                    guard safeName(name),
                          fstatat(parent, name, &attrs, AT_SYMLINK_NOFOLLOW) == 0,
                          attrs.st_dev == device else { continue }
                    let kind = attrs.st_mode & S_IFMT
                    guard kind == S_IFREG || kind == S_IFDIR else { continue }
                    let folder = kind == S_IFDIR
                    let url = dir.appendingPathComponent(name, isDirectory: folder)
                    guard metadataOK(attrs, url, folder: folder) else { continue }
                    if folder {
                        guard level < 32 else { throw tooDeep }
                        try descend(parent, name, attrs) { try walk($0, url, prefix + name + "/", level + 1) }
                    } else {
                        paths.append(prefix + name)
                    }
                }
            }
            try walk(fd, root, "", 0)
        }
        return paths.sorted()
    }

    static func checkedFile(_ relative: String, under root: URL) throws -> URL {
        let parts = relative.components(separatedBy: "/")
        guard parts.count <= 33, parts.allSatisfy(safeName) else { throw unavailable }
        return try withRoot(root) { fd, device in
            func verify(_ parent: Int32, _ dir: URL, _ i: Int) throws -> URL {
                var attrs = stat()
                let name = parts[i]
                let folder = i + 1 < parts.count
                let url = dir.appendingPathComponent(name, isDirectory: folder)
                guard fstatat(parent, name, &attrs, AT_SYMLINK_NOFOLLOW) == 0,
                      attrs.st_dev == device, attrs.st_mode & S_IFMT == (folder ? S_IFDIR : S_IFREG),
                      metadataOK(attrs, url, folder: folder) else { throw unavailable }
                if !folder { return url }
                return try descend(parent, name, attrs) { try verify($0, url, i + 1) }
            }
            return try verify(fd, root, 0)
        }
    }

    static let projectExtensions = ["als", "txt", "rpp", "rpp-bak", "fcpxml"]

    static func readList(at url: URL) throws -> Data {
        try validateLocation(url, folder: false)
        guard projectExtensions.contains(url.pathExtension.lowercased()) else {
            throw Failure("Choisis un fichier ALS, RPP, RPP-BAK, FCPXML ou TXT.")
        }
        // O_EVTONLY vérifie le type sans lire le contenu ni ouvrir un tube.
        let probe = open(url.path, O_EVTONLY | O_NOFOLLOW_ANY | O_CLOEXEC | O_NONBLOCK)
        guard probe >= 0 else { throw unavailable }
        defer { close(probe) }
        var attrs = stat()
        guard fstat(probe, &attrs) == 0, attrs.st_mode & S_IFMT == S_IFREG,
              metadataOK(attrs, URL(fileURLWithPath: url.path, isDirectory: false), folder: false)
        else { throw unavailable }
        guard attrs.st_size <= maxBytes else { throw oversized }
        let fd = open(url.path, O_RDONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW_ANY | O_NOCTTY)
        guard fd >= 0 else { throw unavailable }
        defer { close(fd) }
        var live = stat()
        guard fstat(fd, &live) == 0, live.st_ino == attrs.st_ino,
              live.st_dev == attrs.st_dev, live.st_flags & UInt32(SF_DATALESS) == 0 else { throw unavailable }
        var input = Data()
        var bytes = [UInt8](repeating: 0, count: 65536)
        while true {
            try Task.checkCancellation()
            let size = Darwin.read(fd, &bytes, min(65536, maxBytes + 1 - input.count))
            if size < 0 && errno == EINTR { continue }
            guard size >= 0 else { throw unavailable }
            if size == 0 { break }
            guard input.count + size <= maxBytes else { throw oversized }
            input.append(contentsOf: bytes.prefix(size))
        }
        guard input.count == attrs.st_size else { throw unavailable }
        return input
    }
}
