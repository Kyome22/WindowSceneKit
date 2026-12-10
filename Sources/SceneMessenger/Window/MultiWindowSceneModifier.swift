/*
 MultiWindowSceneModifier.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/07/09.
 
*/

import SwiftUI

@MainActor struct MultiWindowSceneModifier: @preconcurrency _SceneModifier {
    @State private var sceneRepresentable: MultiWindowSceneRepresentable
    @Binding private var isPresented: Bool
    private var itemID: AnyHashable?
    private var windows: () -> [NSWindow]

    init(isPresented: Binding<Bool>, itemID: AnyHashable?, windows: @escaping () -> [NSWindow]) {
        sceneRepresentable = .init(closeAction: { isPresented.wrappedValue = false })
        _isPresented = isPresented
        self.itemID = itemID
        self.windows = windows
    }

    func body(content: SceneContent) -> some Scene {
        content
            .onChange(of: isPresented, initial: true) { _, newValue in
                if newValue {
                    sceneRepresentable.open(windows: windows)
                } else {
                    sceneRepresentable.close()
                }
            }
            .onChange(of: itemID) { oldValue, newValue in
                guard isPresented, oldValue != nil, newValue != nil else { return }
                sceneRepresentable.reopen(windows: windows)
            }
    }
}
