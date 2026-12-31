import Foundation
import zlib

@main
struct AbletonTests {
    /// Compresse des données inventées en mémoire. Le test d’inflation réutilise le même bloc.
    private static func gzip(_ data: Data, repeats: Int = 1) -> Data {
        var stream = z_stream()
        let status = deflateInit2_(&stream, 1, Z_DEFLATED, 31, 8, Z_DEFAULT_STRATEGY,
                                  ZLIB_VERSION, Int32(MemoryLayout<z_stream>.size))
        precondition(status == Z_OK)
        defer { deflateEnd(&stream) }
        var result = Data()
        var bytes = [UInt8](repeating: 0, count: 65536)
        data.withUnsafeBytes { input in
            bytes.withUnsafeMutableBufferPointer { output in
                for index in 1...repeats {
                    stream.next_in = UnsafeMutablePointer(mutating: input.bindMemory(to: Bytef.self).baseAddress)
                    stream.avail_in = uInt(data.count)
                    let final = index == repeats
                    repeat {
                        stream.next_out = output.baseAddress
                        stream.avail_out = uInt(output.count)
                        let code = deflate(&stream, final ? Z_FINISH : Z_NO_FLUSH)
                        precondition(code == Z_OK || code == Z_STREAM_END)
                        result.append(output.baseAddress!, count: output.count - Int(stream.avail_out))
                        if code == Z_STREAM_END { return }
                    } while stream.avail_in > 0 || final
                }
            }
        }
        return result
    }

    static func main() throws {
        var checks = 0
        func accept(_ data: Data, _ expected: [String]) throws {
            let got = try AbletonReader.read(data: data)
            precondition(got == expected, "Résultat inattendu à l’essai \(checks + 1)")
            checks += 1
        }
        func reject(_ input: Data, containing fragment: String? = nil) {
            do {
                _ = try AbletonReader.read(data: input)
                fatalError("Entrée acceptée à l’essai \(checks + 1)")
            } catch {
                precondition(error is LocalizedError && !error.localizedDescription.contains("SENTINEL"))
                if let fragment { precondition(error.localizedDescription.contains(fragment)) }
                checks += 1
            }
        }
        func xml(_ body: String) -> Data {
            Data("""
            <?xml version="1.0" encoding="UTF-8"?>
            <Ableton MajorVersion="5" MinorVersion="12.0_12402" Creator="Ableton Live 12">
              <LiveSet><Tracks><AudioTrack><DeviceChain><MainSequencer><Sample><ArrangerAutomation>
                <Events><AudioClip>\(body)</AudioClip></Events>
              </ArrangerAutomation></Sample></MainSequencer></DeviceChain></AudioTrack></Tracks></LiveSet>
            </Ableton>
            """.utf8)
        }
        func ref(_ path: String, _ relative: String = "") -> String {
            "<SampleRef><FileRef><RelativePath Value=\"\(relative)\"/><Path Value=\"\(path)\"/></FileRef></SampleRef>"
        }

        let original = xml(ref("/Disque/Été &amp; mix.WAV", "Samples/Fichier.wav") +
                           ref("C:\\Video\\Test.mov") + ref("", "../Samples/Voix.aif") +
                           ref("/Disque/Été &amp; mix.WAV") + ref("file:///Musique/Prise%201.flac") +
                           ref("D:/Film/Ext.mp4"))
        let expected = ["/Disque/Été & mix.WAV", "C:\\Video\\Test.mov", "../Samples/Voix.aif",
                        "/Musique/Prise 1.flac", "D:/Film/Ext.mp4"]
        let valid = gzip(original)
        try accept(valid, expected)
        try accept(original, expected)
        try accept(Data([239,187,191]) + original, expected)
        try accept(xml("<SampleRef><FileRef><Path Value='/A.wav'/><RelativePath Value='B.wav'/></FileRef></SampleRef>"),
                   ["/A.wav"])
        try accept(xml("<MultiSampler>" + ref("/Pads/touche.aiff") + "</MultiSampler>" +
                       "<PluginDevice>" + ref("/Plugin/ignore.aif") + "</PluginDevice>" +
                       "<LastPresetRef>" + ref("/Ignore.wav") + "</LastPresetRef>" +
                       "<SourceContext>" + ref("/Archive.wav") + "</SourceContext>" +
                       "<FileRef><Path Value='/pas-un-sample.wav'/></FileRef>" +
                       ref("/Preset.adv") + ref("/Plug.vst") + ref("/Photo.png") + ref("/Media.wav.asd")),
                   ["/Pads/touche.aiff"])
        try accept(xml(ref("file://localhost/Mix%20D.mp3") + ref("smb://serveur/A.wav", "Audio/B.wav")),
                   ["/Mix D.mp3","Audio/B.wav"])
        for path in ["https://example.invalid/SENTINEL.wav", "file://host/SENTINEL.mov",
                     "\\\\host\\SENTINEL.wav", "//host/SENTINEL.wav", "file:////host/SENTINEL.wav",
                     "file:///test%00SENTINEL.wav", "/SENTINEL.txt", "/SENTINEL.wav/"] {
            reject(xml(ref(path)))
        }
        reject(xml(ref("", "//host/SENTINEL.wav")))
        reject(Data())
        reject(Data([31,139,8]))
        reject(valid.dropLast(1))
        reject(valid + valid)
        reject(valid + Data([0]))
        var corrupt = valid
        corrupt[corrupt.count - 8] ^= 0xff
        reject(corrupt)
        reject(gzip(original.dropLast(1)))
        reject(Data("<Ableton><Preset>\(ref("/SENTINEL.wav"))</Preset></Ableton>".utf8))
        reject(Data("<Autre><LiveSet>\(ref("/SENTINEL.wav"))</LiveSet></Autre>".utf8))
        reject(Data("<!DOCTYPE Ableton SYSTEM 'file:///SENTINEL'><Ableton><LiveSet/></Ableton>".utf8), containing: "XML")
        reject(Data("<!DOCTYPE Ableton [<!ENTITY x 'SENTINEL'>]><Ableton><LiveSet/></Ableton>".utf8), containing: "XML")
        reject(Data("<?xml version='1.0' encoding='UTF-7'?><Ableton><LiveSet/></Ableton>".utf8), containing: "XML")
        reject(xml(String(repeating: "<x>", count: 130) + ref("/SENTINEL.wav") + String(repeating: "</x>", count: 130)))
        let paths = (0..<5000).map { "/\($0).wav" }
        let refs = paths.map { ref($0) }.joined()
        try accept(gzip(xml(refs + ref(paths[1]))), paths)
        reject(xml(refs + ref("/SENTINEL.wav")), containing: "5 000")
        reject(Data(repeating: 97, count: 8 * 1024 * 1024 + 1), containing: "8 Mio")
        reject(gzip(Data(repeating: 97, count: 65536), repeats: 1025), containing: "64 Mio")
        print("\(checks) contrôles de lecture des Live Sets réussis.")
    }
}
