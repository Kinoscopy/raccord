import Foundation

@main
struct ImportTests {
    static func main() throws {
        var count = 0
        func accept(_ text: String, _ ext: String, _ expected: [String]) throws {
            let got = try ReferenceReader.read(data: Data(text.utf8), extension: ext)
            guard got == expected else { fatalError("Résultat incorrect à l’essai \(count + 1)") }
            count += 1
        }
        func reject(_ text: String, _ ext: String, data: Data? = nil) {
            do {
                _ = try ReferenceReader.read(data: data ?? Data(text.utf8), extension: ext)
                fatalError("Entrée acceptée à l’essai \(count + 1)")
            } catch {
                precondition(error is LocalizedError && !error.localizedDescription.contains("SENTINEL"))
                count += 1
            }
        }

        try accept("\u{FEFF}/Vol/Fond vert.mov\r\n\"Voix 2.wav\"\r\n/Vol/Fond vert.mov\n../Autre.avi",
                   "TXT", ["/Vol/Fond vert.mov", "Voix 2.wav", "../Autre.avi"])
        try accept("C:\\Dossier\\Piano.wav\nD:/Voix.wav\nfile:///C:/Essai%201.wav", "txt",
                   ["C:\\Dossier\\Piano.wav", "D:/Voix.wav", "C:/Essai 1.wav"])
        try accept("file://localhost/Disque/%C3%89t%C3%A9%20%231.wav\nfile:///A%2520B.mov", "txt",
                   ["/Disque/Été #1.wav", "/A%20B.mov"])
        try accept("https://example.invalid/x\nfile://machine/x\n\\\\Serveur\\Essai.wav\n//nas/f\nson.wav",
                   "txt", ["son.wav"])
        try accept("toto.mp4\r\u{1}fin.mov\n./\tfin.wav\nfile:///test%00s.wav\nfile:///a%0Ab.txt\nfile:////remote/path.wav",
                   "txt", ["toto.mp4"])
        try accept("""
            <REAPER_PROJECT 0.1
              <TRACK
                FILE "ignoré.wav"
                <ITEM
                  <SOURCE SECTION
                    <SOURCE WAVE
                      FILE "Prises/Essai 1.wav" 1
                    >
                  >
                  <SOURCE VIDEO
                    FILE '../Été 02.mov'
                  >
                  <SOURCE WAVE
                    FILE `C:\\Mes prises\\O'Neil.wav`
                    FILE test.aiff 2
                    FILE "Prises/Essai 1.wav" 1
                    FILE "https://example.invalid/fichier.wav"
                  >
                >
              >
            >
            """, "rpp", ["Prises/Essai 1.wav", "../Été 02.mov", "C:\\Mes prises\\O'Neil.wav", "test.aiff"])
        try accept("""
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE fcpxml>
            <fcpxml version="1.11"><resources>
              <asset id="r1" src="file:///Extrait%20A.mov"/>
              <asset id="r2">
                <media-rep kind="proxy-media" src="file:///proxy.mov"/>
                <media-rep kind="original-media" src="file:///Prise%20B%20&amp;%20C.mov"/>
              </asset>
              <asset id="r3" src="file://serveur/prise.mov"/>
              <asset id="r4" src="https://example.invalid/prise.mov"/>
              <effect src="file:///effect.mov"/>
            </resources></fcpxml>
            """, "fcpxml", ["/Extrait A.mov", "/Prise B & C.mov"])
        reject("", "txt")
        reject("SENTINEL", "mp3")
        reject("file://example.invalid/SENTINEL", "txt")
        reject("FILE \"SENTINEL\"", "rpp")
        reject("<SOURCE VIDEO\nFILE x.mov", "rpp")
        reject("<SOURCE VIDEO\nFILE \"SENTINEL\n>", "rpp")
        reject("<fcpxml><asset src=\"SENTINEL\"/>", "fcpxml")
        reject("<other><asset src=\"SENTINEL\"/></other>", "fcpxml")
        reject("<!DOCTYPE fcpxml [<!ENTITY x 'SENTINEL'>]><fcpxml><asset src='&x;'/></fcpxml>", "fcpxml")
        reject("<!DOCTYPE fcpxml SYSTEM 'file:///SENTINEL'><fcpxml><asset src='file:///a'/></fcpxml>", "fcpxml")
        reject("<?xml version='1.0' encoding='UTF-16'?><fcpxml><asset src='SENTINEL'/></fcpxml>", "fcpxml")
        reject("", "txt", data: Data([255, 254, 1, 0]))
        reject("", "txt", data: Data(repeating: 97, count: 8 * 1024 * 1024 + 1))
        let paths = (0..<5000).map { "prise-\($0).wav" }
        let joined = paths.joined(separator: "\n")
        try accept(joined + "\nprise-0.wav", "txt", paths)
        reject(joined + "\nSENTINEL.wav", "txt")
        reject("<fcpxml>" + paths.map { "<asset src='\($0)'/>" }.joined() + "<asset src='SENTINEL'/></fcpxml>", "fcpxml")
        print("\(count) contrôles du lecteur réussis.")
    }
}
