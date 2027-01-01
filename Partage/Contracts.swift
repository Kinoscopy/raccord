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
        #"(^|[^a-z])j['’]|(^|[^a-z])(la bonne (piste|prise|version)|le bon (fichier|media|emplacement)|est (bien |certainement )?(le meme|la meme|identique|l['’]original|confirme|authentique)|sont (bien )?(identiques|les memes|confirmes)|avec certitude|sans (aucun )?doute|a coup sur|garantie?|prouve que|confirme que|correspond forcement)([^a-z]|$)"#,
        #"(^|[^a-z])(piste|prise|fichier|option|emplacement) (du haut|du bas|de droite|de gauche|a droite|a gauche)([^a-z]|$)|(^|[^a-z])(inutile de (verifier|comparer|controler)|pas besoin de (verifier|comparer|controler)|aucune verification n['’]est (necessaire|utile)|est (forcement|certainement) (la bonne|le bon)|choisis|selectionne|retiens|retenez|validez|confirmez|cliquez?|supprimez?|effacez?|deplacez?|renommez?|remplacez?|telechargez?|installez?|executez?)([^a-z]|$)|(^|[^a-z])(gard(e|er|ez)|valid(e|er|ez)|confirm(e|er|ez)|associ(e|er|ez)|reli(e|er|ez)|adopt(e|er|ez)|li(e|er|ez)|ouvr(e|ir|ez))(-l(a|e|es)| (plutot |maintenant )?((la|le|les|cette|ce|ces|cet|une|un) (piste|prise|fichier|emplacement|option|version|media)s?|celui|celle))([^a-z]|$)|(^|[^a-z])(la |le |les )(valider|confirmer|garder|retenir|choisir|associer|relier)([^a-z]|$)"#,
        #"(^|[^a-z])(favoris(e|ez|er|ons)|opte(ra|ras|rons|rez|ront)|retient|retenons|retiendra(i|s|it|ient|is|ons|ez|nt)?|conserv(e|ez|er|ons)|adopt(e|ez|er|ons)|prendr(e|a|ez|ons)|prenons|tranch(e|ez) en faveur de|a garder|ne (garde|gardez|garder|conserve|conservez|conserver) que|gard(e|er|ez) (uniquement|seulement|la plus|le plus)|remplacer (la|le|les|cette|ce)|garde[-‐‑]l(a|e|es))([^a-z]|$)"#
    ]
    // Exception limitée à une phrase descriptive complète. Les autres règles restent actives.
    private static let descriptiveCheck = #"^((comparer (la duree|les durees)( des (fichiers|medias|extraits)( (deja )?(selectionnes|choisis))?| des (prises|pistes|versions)( (deja )?(selectionnees|choisies))?)? (pour|afin de) (reperer|detecter|identifier|deceler) (une (coupure|coupe|prise tronquee|difference de longueur)|un (ecart|ecart de duree|extrait tronque)))|(comparer les formes d['’]onde( des (fichiers|medias|extraits)( (deja )?(selectionnes|choisis))?| des (prises|pistes|versions)( (deja )?(selectionnees|choisies))?)? (pour|afin de) (reperer|detecter|identifier|deceler) (un (decalage|silence|pic)|une (coupure|coupe|difference de niveau)))|(ecouter (le debut|la fin|un passage|le son|un extrait|les extraits|chaque prise)( des (fichiers|medias|extraits)( (deja )?(selectionnes|choisis))?| des (prises|pistes|versions)( (deja )?(selectionnees|choisies))?)? (pour|afin de) (reperer|detecter|identifier|deceler) (une (coupure|coupe|syllabe coupee|voix differente|difference de voix|saturation)|un (bruit|bruit de fond|silence|decalage|clic|mot coupe))))(,? sans ((choisir|selectionner|retenir) (de (prise|piste|version|fichier|media)|entre les (prises|pistes|versions|fichiers))|privilegier (une (prise|piste|version)|un (fichier|media))|faire de (choix|selection)))?[.]?$"#
    private static let verificationSentence = #"^(puis |ensuite )?((verifie|compare|controle|examine)z? (la duree|les durees|le format|les formats|le son|la forme d['’]onde|les formes d['’]onde|les metadonnees|la frequence d['’]echantillonnage|le nombre de canaux|le dossier parent|les dossiers parents|le chemin d['’]origine|les chemins d['’]origine)( du media| des medias| du fichier| des fichiers| des prises| des extraits)?|ecoutez? (un extrait|les extraits|le son|un passage|les prises|chaque extrait|chaque prise|les enregistrements))( dans (le|ton|votre) logiciel)?$"#

    private static let otherColon = #"[：﹕∶꞉]"#
    private static let proseColon = #"^[\p{Latin}\p{M}\p{Zs}…()«»‘’'“”,.?!;–—-]+:\p{Zs}+[\p{Latin}\p{M}\p{Zs}…()«»‘’'“”,.?!;–—-]+$"#
    private static let checkStart = #"^(comparer|ecouter|examiner|observer|controler|verifier|visionner|superposer|mesurer|inspecter|comparaison|verification|analyse|verifiez?|comparez?|examinez?|controlez?|ecoutez?|durees?|formes? d['’]onde|synchronisation|image|son|une (comparaison|ecoute|verification)|la (comparaison|duree|forme d['’]onde)|l['’]ecoute|le (son|controle))([ '’]|$)"#
    private static let checkSubject = #"(^|[^a-z])(durees?|longueurs?|ondes?|sons?|sonores?|audio|images?|video|visuel[a-z]*|extraits?|passages?|ecoutes?|ecouter|frequences?|canaux|rythmes?|spectres?|metadonnees|decalages?|silences?|coupures?|synchronisation|voix|montage|synchronisme|synchronis[a-z]*|bruits?|resolutions?|contrastes?|couleurs?|volumes?|amplitudes?)([^a-z]|$)"#
    private static let unsafeColon = #"(^|[^a-z])(https?|www|ftp|file|mailto|data|javascript|shell|bash|cmd|powershell|sudo|terminal|commandes?|scripts?|lien|url|formate[rz]?|detruire|detruisez|telecharg[a-z]*|install[a-z]*|execut[a-z]*|supprim[a-z]*|cliqu[a-z]*|appuie[rz]?|appuyez|lance[zr]?|ouvr[a-z]*|deplac[a-z]*|effac[a-z]*|renomm[a-z]*|remplac[a-z]*|copie[rz]?|colle[rz]?|gliss[a-z]*|valid[a-z]*|confirm(e|er|ez)|gard(e|er|ez)|reli(e|er|ez)|associ(e|er|ez)|modifie[rz]?|retir(e|er|ez)|choix|retenir|sauvegard[a-z]*|import(e|er|ez)|enregistr(e|er|ez)|conserv(e|er|ez)|accepte[zr]?|va|allez|il suffit de|aucune? (verification|controle) (n['’]est )?(utile|necessaire)|bonne (prise|piste|version)|certainement|forcement|sans erreur|celui|celle)([^a-z]|$)"#
    private static let endsLabel = #"(^| )(https?|www|file|mailto|ftp|data|javascript|[a-z])$"#
    private static let afterColon = #"^[a-z][a-z'’]+[ ,;.!?’-]"#

    // La réponse affichée reste identique. Un guillemet intérieur
    // ou isolé n'est jamais retiré pour faire passer la règle de forme.
    private static func checkedTypography(_ source: String) -> String {
        var s = source
        if s.hasPrefix("\""), s.hasSuffix("\""), s.unicodeScalars.filter({ $0 == "\"" }).count == 2 {
            s = String(s.dropFirst().dropLast()).trimmingCharacters(in: CharacterSet(charactersIn: " "))
        }
        return s.replacingOccurrences(of: "\u{2010}", with: "-")
                .replacingOccurrences(of: "\u{2011}", with: "-")
    }

    // Ne jamais réécrire la réponse affichée. Une explication doit pouvoir
    // se lire comme deux propositions et rester sûre si on enlève le signe.
    private static func punctuationCheck(_ text: String, _ folded: String) -> String {
        if text.range(of: otherColon, options: .regularExpression) != nil { return ":" }
        guard text.contains(":") else { return folded }
        let text = checkedTypography(text)
        let folded = checkedTypography(folded)
        let pieces = folded.components(separatedBy: ":")
        guard pieces.count == 2, !text.contains("\n"),
              text.range(of: proseColon, options: .regularExpression) != nil else { return folded }
        let left = pieces[0].trimmingCharacters(in: .whitespacesAndNewlines)
        let right = pieces[1].trimmingCharacters(in: .whitespacesAndNewlines)
        let joined = left + " " + right
        guard left.range(of: checkStart, options: .regularExpression) != nil,
              left.range(of: endsLabel, options: .regularExpression) == nil,
              right.range(of: afterColon, options: .regularExpression) != nil,
              right.contains(" "),
              joined.range(of: checkSubject, options: .regularExpression) != nil,
              joined.range(of: unsafeColon, options: .regularExpression) == nil else { return folded }
        for (index, pattern) in unsafePatterns.enumerated() where index != 2 {
            // « un » ou « une » peut introduire la suite de la phrase. Les repères dans chaque partie restent contrôlés.
            if index == 3 && (right.hasPrefix("une ") || right.hasPrefix("un ")) { continue }
            if joined.range(of: pattern, options: .regularExpression) != nil { return folded }
        }
        // Le point rend les impératifs après le deux-points visibles au filtre.
        return left + ". " + right
    }

    static func allowed(_ text: String) -> Bool {
        guard text.unicodeScalars.count <= 600,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              text.range(of: #"(?i:(piste|prise|fichier|emplacement|option))\s+A([^a-zA-Z]|$)"#,
                         options: .regularExpression) == nil else { return false }
        let normalized = text.folding(options: [.diacriticInsensitive, .widthInsensitive],
                                  locale: Locale(identifier: "fr_FR")).lowercased()
            .replacingOccurrences(of: #"[^\S\n]+"#, with: " ", options: .regularExpression)
        let folded = punctuationCheck(text, normalized)
        for (index, pattern) in unsafePatterns.enumerated() {
            guard folded.range(of: pattern, options: .regularExpression) != nil else { continue }
            if (index == 1 || index == 5),
               checkedTypography(folded).range(of: descriptiveCheck, options: .regularExpression) != nil {
                continue
            }
            // Seuls les impératifs de vérification strictement délimités sont admis.
            guard index == 2 else { return false }
            for part in folded.components(separatedBy: CharacterSet(charactersIn: ".!?\n")) {
                let sentence = part.trimmingCharacters(in: .whitespacesAndNewlines)
                if sentence.range(of: pattern, options: .regularExpression) != nil,
                   sentence.range(of: verificationSentence, options: .regularExpression) == nil {
                    return false
                }
            }
        }
        return true
    }
}
