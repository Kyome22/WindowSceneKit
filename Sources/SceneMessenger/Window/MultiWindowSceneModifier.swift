/*
 MultiWindowSceneModifier.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/07/09.
 
*/

import SwiftUI

@MainActor struct MultiWindowSceneModifier<Payload: Sendable>: @preconcurrency _SceneModifier {
    @State private var sceneRepresentable: MultiWindowSceneRepresentable
    @Binding private var isPresented: Bool
    private var key: WindowSceneKey<Payload>
    private var windows: (Payload?) -> [NSWindow]

    init(isPresented: Binding<Bool>, key: WindowSceneKey<Payload>, windows: @escaping (Payload?) -> [NSWindow]) {
        sceneRepresentable = .init(closeAction: { isPresented.wrappedValue = false })
        _isPresented = isPresented
        self.key = key
        self.windows = windows
    }

    func body(content: SceneContent) -> some Scene {
        content.onChange(of: isPresented, initial: true) { _, newValue in
            if newValue {
                let payload = WindowStateStore.payloads[key.id] as? Payload
                sceneRepresentable.open(windows: windows(payload))
            } else {
                sceneRepresentable.close()
                WindowStateStore.payloads.removeValue(forKey: key.id)
            }
        }
    }
}
