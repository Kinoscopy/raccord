import Foundation

/// Toutes les réponses sont inventées, en mémoire, sans dialogue avec un moteur.
@main
struct ProviderTests {
    private struct Step: Sendable {
        let path: String
        let result: String
        init(_ path: String, _ result: String) {
            self.path = path
            self.result = result
        }
    }

    private actor Script {
        var steps: [Step]
        var payloads = [Data?]()
        let engine: Engine

        init(_ engine: Engine, _ steps: [Step]) {
            self.engine = engine
            self.steps = steps
        }

        func answer(_ source: Engine, path: String, sent: Data?) throws -> Data {
            precondition(!steps.isEmpty && engine == source)
            let step = steps.removeFirst()
            precondition(path == step.path)
            precondition((sent == nil) == ["/api/ps","/api/v1/models"].contains(path))
            payloads.append(sent)
            return Data(step.result.utf8)
        }

        nonisolated func client() -> Providers {
            Providers { source, path, body in
                try await self.answer(source, path: path, sent: body)
            }
        }
        func complete() -> Bool { steps.isEmpty }
    }

    static func main() async throws {
        var checks = 0
        func verify(_ ok: Bool) {
            precondition(ok, "Échec du contrôle \(checks+1)")
            checks += 1
        }
        func refused(_ code: BridgeFailure, _ run: () async throws -> String) async {
            do {
                _ = try await run()
                fatalError("Requête acceptée à tort")
            } catch {
                verify(error as? BridgeFailure == code)
            }
        }
        let lm = "org/qwen-3.5@q4:2"
        let list = Step("/api/v1/models", """
        {"models":[
            {"type":"llm","key":"org/qwen-3.5","size_bytes":4000000000,"loaded_instances":[
              {"id":"\(lm)"},{"id":"\(lm)"},{"id":"local-2"},{"id":"x","remote_host":"abc"},
              {"id":"a","is_local":false},{"id":"b","lmLink":true},{"id":"c","source":"LM Link"},
              {"id":"d","config":{"is-remote":true}},{"id":"bad/../id"},{"id":"llm-A:cloud"},{"id":"file:///test"},{"id":"bad\\nname"}]},
            {"type":"llm","key":"ignore:remote","size_bytes":20,"loaded_instances":[{"id":"alias"}]},
            {"type":"embedding","size_bytes":22,"loaded_instances":[{"id":"pas-un-llm"}]},
            {"type":"llm","size_bytes":1,"loaded_instances":[]},
            {"type":"llm","size_bytes":true,"loaded_instances":[{"id":"bool"}]},
            {"type":"llm","size_bytes":0,"loaded_instances":[{"id":"empty"}]}
        ]}
        """)
        let empty = Step("/api/v1/models", #"{"models":[]}"#)
        let model = "org/local-v2:7b"
        let ps = Step("/api/ps", """
        {"models":[{"model":"\(model)","name":"\(model)","size":50000},
            {"name":"distant","size":1,"remote_model":"xyz"},{"name":"qwen:cloud","size":500},
            {"name":"inconnu","size":0},{"name":"org/encoder","size":1,"capabilities":["embedding"]},
            {"model":"bad path","size":5},{"name":"invalide","size":"42"},{"name":"org/toto:remote","size":42},
            {"name":"modele-1","size":800},{"model":"alias","name":"ez:cloud","size":10}]}
        """)
        let show = Step("/api/show", #"{"capabilities":["completion","tools"],"model_info":{"general.architecture":"qwen"}}"#)
        let chat = Step("/api/chat", #"{"message":{"role":"assistant","content":"Des prises différentes peuvent porter le même nom.","thinking":"SENTINEL"},"done":true}"#)
        let lmAdvice = Step("/v1/chat/completions", """
        {"choices":[{"message":{"role":"assistant","content":"<think>SENTINEL</think>  Un nom commun ne suffit pas. ","reasoning_content":"SENTINEL"}}]}
        """)
        let prompt = "Trois médias absents."
        let scenario = Script(.lmStudio, [list,list,lmAdvice,empty])
        let local = scenario.client()
        try verify(await local.models(.lmStudio) == [lm,"local-2"])
        try verify(await local.advise(.lmStudio, model: lm, prompt: prompt) == "Un nom commun ne suffit pas.")
        await refused(.changed) { try await local.advise(.lmStudio, model: lm, prompt: prompt) }
        verify(await scenario.complete())
        let ollama = Script(.ollama, [ps,ps,show,chat])
        let other = ollama.client()
        try verify(await other.models(.ollama) == [model,"modele-1"])
        try verify(await other.advise(.ollama, model: model, prompt: prompt) == "Des prises différentes peuvent porter le même nom.")
        verify(await ollama.complete())
        let info = try JSONSerialization.jsonObject(with: await ollama.payloads[2]!) as! [String:String]
        verify(info == ["model":model])
        for (engine, data) in [(Engine.ollama,await ollama.payloads[3]!), (.lmStudio,await scenario.payloads[2]!)] {
            let input = try JSONSerialization.jsonObject(with: data) as! [String:Any]
            let messages = input["messages"] as! [[String:String]]
            verify(messages.map { $0["role"] } == ["system","user"] && messages[1]["content"] == prompt)
            verify(messages[0]["content"]!.contains("français"))
            verify(input["model"] as? String == (engine == .lmStudio ? lm : model))
            verify(input["tools"] == nil && input["stream"] as? Bool == false)
            if engine == .ollama { verify(input["think"] as? Bool == false) }
        }

        let blocked = Providers { _,_,_ in fatalError("Aucun appel attendu") }
        for invalid in ["", "a:cloud","org/name:4b-cloud","lmlink:1", "b:REMOTE", "a//b","a/../b", "/tmp/b","a\nb",
                        "a?q","a\\b","x:8000/y","http://host","org/%2e%2e/x",String(repeating:"x",count:161)] {
            await refused(.invalid) { try await blocked.advise(.ollama, model: invalid, prompt: prompt) }
        }
        await refused(.tooLarge) { try await blocked.advise(.lmStudio, model: lm, prompt: String(repeating:"é",count:4097)) }
        await refused(.invalid) { try await blocked.advise(.lmStudio, model: lm, prompt: " ") }
        for (json,code) in [
            (#"{"capabilities":["completion"],"remote_host":"https://example.invalid"}"#,BridgeFailure.rejected),
            (#"{"remote_model":"xyz"}"#,.rejected),
            (#"{"capabilities":["embedding"],"details":{"format":"gguf"}}"#,.incompatible),
            (#"{"capabilities":["completion"]}"#,.incompatible),
            (#"{"model_info":{}}"#,.incompatible),
            (#"{"error":"SENTINEL"}"#,.rejected),
            ("SENTINEL",.incompatible)
        ] {
            let probe = Script(.ollama,[ps,Step("/api/show",json)])
            await refused(code) { try await probe.client().advise(.ollama, model: model, prompt: prompt) }
            verify(await probe.complete())
        }
        func answer(_ raw: String) async throws -> String {
            let result = try JSONSerialization.data(withJSONObject: ["message":["content":raw],"done":true])
            let script = Script(.ollama,[ps,show,Step("/api/chat",String(decoding: result,as: UTF8.self))])
            return try await script.client().advise(.ollama, model: model, prompt: prompt)
        }
        try verify(await answer("SENTINEL</THINK>\nUn indice") == "Un indice")
        try verify(await answer("Fin.<analysis>SENTINEL") == "Fin.")
        try verify(await answer("<thought>SECRET</thought>\n<think>SECRET</think>Début\u{0} !") == "Début !")
        try verify(await answer(String(repeating:"à",count:600)).count == 600)
        for risk in ["P2 en premier.", "Choisis l’autre piste.", "Le fichier est identique.",
                     "https://example.invalid", "Piste B", "Piste A", "Piste deux",
                     "Confirme la prise.", "Tu devrais choisir la dernière.", "Va dans /Users/",
                     "Un indice.\nOuvre la piste.", "J’ai vérifié le fichier.", "P１２",
                     "Lance un programme", "P1", "P 2", String(repeating:"à",count:601)] {
            await refused(.unsafeReply) { try await answer(risk) }
        }
        try verify(await answer("Le dossier parent ne confirme pas le contenu.") == "Le dossier parent ne confirme pas le contenu.")
        await refused(.emptyReply) { try await answer("<think>SENTINEL") }
        await refused(.emptyReply) { try await answer(" \n ") }
        let fail = Providers { _,_,_ in throw BridgeFailure.unauthorized }
        await refused(.unauthorized) { try await fail.advise(.lmStudio, model: lm, prompt: prompt) }
        let transport = Providers { _,_,_ in throw NSError(domain:"SENTINEL",code:-1) }
        await refused(.offline) { try await transport.advise(.lmStudio, model: lm, prompt: prompt) }
        let stop = Providers { _,_,_ in throw CancellationError() }
        await refused(.cancelled) { try await stop.advise(.lmStudio, model: lm, prompt: prompt) }
        print("\(checks) contrôles simulés des deux moteurs réussis.")
    }
}
