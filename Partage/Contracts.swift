import Foundation
enum Engine: String, Codable, CaseIterable, Sendable { case lmStudio, ollama }
enum BridgeFailure: String, Error, Codable, Sendable { case offline, unauthorized, invalid, rejected, timeout, tooLarge, unavailable, cancelled, incompatible, noModel, changed, emptyReply, unsafeReply }

// Garde-fou lexical pour les erreurs courantes. Les réponses restent du texte
// inerte et ne sont jamais interprétées comme une décision ou une action.
enum Explanation {
    private static let unsafePatterns = [
        #"[\p{N}/\\<>@#$~|_=:]|https?\b|www\.|[a-z]\.[a-z]"#,
        #"(^|[^a-z])(p|premiere?|seconde?|derniere?|[a-z]+ieme|choisi[a-z]*|selectionn[a-z]*|recommand[a-z]*|privilegi[a-z]*|prefere[a-z]*|opter|optez?|retiens|retenez|retenir|gardez|prends|prenez|tu (dois|devrais)|vous (devez|devriez)|il faut|je|moi|nous)([^a-z]|$)"#,
        #"(^|[.!?;,\n])\s*(puis |ensuite |donc |alors |a present )?(confirme|valide|verifie|compare|ouvre|clique|execute|lance|telecharge|installe|supprime|ecoute|examine|garde|utilise|copie|colle|controle|teste|lisez|lis)z?([^a-z]|$)"#,
        #"(^|[^a-z])(piste|prise|fichier|emplacement|option) (numero |lettre )?([b-z]|un|une|deux|trois|quatre|cinq|six|sept|huit|neuf|dix|onze|douze|treize|quatorze|quinze|seize|vingt)([^a-z]|$)"#,
        #"(^|[^a-z])j['’]|(^|[^a-z])(la bonne (piste|prise|version)|le bon (fichier|media|emplacement)|est (bien |certainement )?(le meme|la meme|identique|l['’]original|confirme|authentique)|sont (bien )?(identiques|les memes|confirmes)|avec certitude|sans (aucun )?doute|a coup sur|garantie?|prouve que|confirme que|correspond forcement)([^a-z]|$)"#
    ]
    static func allowed(_ text: String) -> Bool {
        guard text.unicodeScalars.count <= 600,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              text.range(of: #"(?i:(piste|prise|fichier|emplacement|option))\s+A([^a-zA-Z]|$)"#,
                         options: .regularExpression) == nil else { return false }
        let folded = text.folding(options: [.diacriticInsensitive, .widthInsensitive],
                                  locale: Locale(identifier: "fr_FR")).lowercased()
            .replacingOccurrences(of: #"[^\S\n]+"#, with: " ", options: .regularExpression)
        return !unsafePatterns.contains { folded.range(of: $0, options: .regularExpression) != nil }
    }
}
