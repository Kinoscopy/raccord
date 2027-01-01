#!/bin/bash
# Tests autonomes sur fichiers fictifs. Aucun compte, sélecteur ni application graphique.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build
export TMPDIR="$PWD/.build/"
verifier_module() {
    local programme="$1"
    shift
    /usr/bin/swiftc -swift-version 5 -target arm64-apple-macosx14.0 -module-cache-path "$PWD/.build/CacheHost" -warnings-as-errors "$@" -lz -o ".build/$programme"
    ".build/$programme"
}
lecture=(Sources/Ableton.swift Sources/Import.swift)
coeur=("${lecture[@]}" Sources/LocalFiles.swift Sources/Matching.swift)
client=(Partage/*.swift Sources/Connector.swift Sources/LocalPanel.swift)
verifier_module TestPanel "${client[@]}" Sources/Matching.swift Sources/Advice.swift Tests/PanelTests.swift
verifier_module TestBridge "${client[@]}" Moteur/{Worker,Router,Providers,Loopback}.swift Tests/BridgeTests.swift
verifier_module TestLoopback Partage/Contracts.swift Moteur/Loopback.swift Tests/LoopbackTests.swift
verifier_module TestExplications Partage/Contracts.swift Tests/ExplanationTests.swift
verifier_module TestProviders Partage/Contracts.swift Moteur/Providers.swift Tests/ProviderTests.swift
verifier_module TestOllama Partage/Contracts.swift Moteur/Providers.swift Tests/OllamaContractTests.swift
verifier_module TestAdvice Partage/Brief.swift Sources/Matching.swift Sources/Advice.swift Tests/AdviceTests.swift
verifier_module TestAbleton Sources/Ableton.swift Tests/AbletonTests.swift
verifier_module TestImport "${lecture[@]}" Tests/ImportTests.swift
verifier_module TestLocal Sources/LocalFiles.swift Tests/LocalFilesTests.swift
verifier_module TestMatching "${coeur[@]}" Tests/MatchingTests.swift
verifier_module TestSession "${coeur[@]}" Partage/Brief.swift Sources/Advice.swift Sources/Workspace.swift Tests/WorkspaceTests.swift
verifier_module TestREAPER "${coeur[@]}" Partage/Brief.swift Sources/Advice.swift Tests/ReaperTests.swift
verifier_module TestReaperWorkspace "${coeur[@]}" Partage/Brief.swift Sources/Advice.swift Sources/Workspace.swift Tests/ReaperWorkspaceTests.swift
verifier_module TestLive "${coeur[@]}" Partage/Brief.swift Sources/Advice.swift Sources/Workspace.swift Tests/LiveIntegrationTests.swift
/bin/cp Ressources/Raccord.icns .build/
verifier_module Preview "${client[@]}" Sources/ModelView.swift "${coeur[@]}" Sources/Workspace.swift Sources/Advice.swift Sources/Interface.swift Sources/Library.swift Documentation/Preview.swift
