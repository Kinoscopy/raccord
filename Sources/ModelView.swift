import SwiftUI

struct ModelView: View {
    @ObservedObject var panel: LocalPanel
    @ObservedObject var options: SheetOptions
    let brief: ComparisonBrief?
    let still: Bool

    var pickerLabel: some View {
        HStack(spacing: 8) {
            Image(systemName: "cpu").foregroundStyle(Ink.mint)
            Text(verbatim: panel.selected ?? "Choisir un modèle").lineLimit(1).truncationMode(.middle)
            Spacer(minLength: 0)
            Image(systemName: "chevron.up.chevron.down").foregroundStyle(Ink.muted)
        }.padding(.horizontal, 12).frame(height: 34)
            .background(Ink.raised, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Ink.line))
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Kicker(brief == nil ? "Serveur sur ce Mac" : "Conseil IA facultatif")
                Spacer()
                Text(panel.engine.endpoint).font(.system(size: 11, design: .monospaced)).foregroundStyle(Ink.muted)
            }
            HStack(spacing: 8) {
                ForEach(Engine.allCases, id: \.self) { engine in
                    let active = panel.engine == engine
                    Button { panel.switchTo(engine) } label: {
                        HStack(spacing: 6) {
                            Image(systemName: active ? "checkmark.circle.fill" : "circle")
                            Text(engine.name).fontWeight(.semibold)
                        }.frame(maxWidth: .infinity).frame(height: 32)
                            .foregroundStyle(active ? Ink.mint : Ink.muted)
                            .background(active ? Ink.mint.opacity(0.10) : Ink.raised, in: RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(active ? Ink.mint.opacity(0.5) : Ink.line))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(active ? .isSelected : [])
                }
            }
            HStack(spacing: 8) {
                if still { pickerLabel }
                else {
                    Menu {
                        ForEach(panel.models, id: \.self) { name in
                            Button { panel.select(name) } label: {
                                if name == panel.selected { Label(name, systemImage: "checkmark") }
                                else { Text(verbatim: name) }
                            }
                        }
                    } label: { pickerLabel }
                    .menuStyle(.borderlessButton).menuIndicator(.hidden)
                    .disabled(panel.models.isEmpty || panel.activity == .listing)
                    .help(panel.selected ?? "Actualise la liste des modèles chargés")
                }
                Button { panel.refresh() } label: {
                    Label("Actualiser", systemImage: "arrow.clockwise")
                }.buttonStyle(ActionStyle(primary: panel.models.isEmpty && panel.activity == nil))
                    .disabled(panel.activity != nil).fixedSize()
            }
            Text(panel.engine == .lmStudio
                 ? "Pour rester sur ce Mac, utilise un modèle local sans relais LM Link."
                 : "Pour rester sur ce Mac, utilise Ollama en mode local, sans modèle cloud.")
                .foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            if panel.models.isEmpty && panel.error == nil && panel.activity == nil {
                Text("Charge un modèle dans \(panel.engine.name) et active son serveur local. Clique sur Actualiser pour lister les modèles chargés.")
                    .foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            } else if !panel.models.isEmpty && panel.selected == nil && panel.activity == nil {
                Text("Choisis un modèle dans la liste.").foregroundStyle(Ink.mint)
            }
            if let brief {
                HStack(spacing: 12) {
                    if panel.activity == nil {
                        Button(panel.answer == nil ? "Expliquer les contrôles" : "Réessayer") {
                            options.advice = false
                            panel.advise(brief)
                        }.buttonStyle(ActionStyle(primary: panel.selected != nil)).disabled(panel.selected == nil)
                    }
                    Button(options.advice ? "Masquer le texte" : "Voir la demande") {
                        options.advice.toggle()
                    }.buttonStyle(.plain).foregroundStyle(Ink.blue)
                }
                Text("L’IA explique comment vérifier le média. Elle ne reçoit ni noms, ni chemins, ni scores, ni numéros de piste.")
                    .foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            }
            if let work = panel.activity {
                HStack {
                    ProgressView().controlSize(.small)
                    Text(work == .listing ? "Recherche des modèles…" : "Préparation du conseil…")
                    Spacer()
                    Button("Annuler") { panel.stop() }.buttonStyle(ActionStyle())
                }
            }
            if let error = panel.error {
                Text(verbatim: error.message(for: panel.engine)).foregroundStyle(Ink.amber)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let brief {
                if options.advice || panel.answer != nil {
                    Divider()
                    Kicker(options.advice ? "Demande au modèle" : (still ? "Contrôle proposé · simulation" : "Contrôle proposé par l’IA"))
                    let text = options.advice ? brief.text : panel.answer
                    if still { response(text) } else { ScrollView { response(text) } }
                }
            } else {
                Divider()
                Text("Dans À départager, ouvre Comparer pour 2 à 24 fichiers. Clique sur Expliquer les contrôles pour obtenir un conseil. Le modèle reste sélectionné pendant la session.")
                    .fixedSize(horizontal: false, vertical: true)
                Text("Le serveur choisi peut conserver des journaux ou relayer des demandes. Raccord ne modifie pas ses réglages.")
                    .foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if brief != nil {
                Label("L’IA peut se tromper. Le choix te revient.", systemImage: "hand.raised")
                    .foregroundStyle(Ink.mint).fontWeight(.medium)
            }
        }.font(.system(size: 12)).lineSpacing(2).padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Ink.side, in: RoundedRectangle(cornerRadius: 12))
    }

    private func response(_ text: String?) -> some View {
        Text(verbatim: text ?? "").font(.system(size: 13))
            .lineSpacing(3).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
