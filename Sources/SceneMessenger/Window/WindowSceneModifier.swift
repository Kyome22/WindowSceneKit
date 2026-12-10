/*
 WindowSceneModifier.swift
 SceneMessenger

 Created by Takuto Nakamura on 2024/12/10.
 
*/

import SwiftUI

@MainActor struct WindowSceneModifier: @preconcurrency _SceneModifier {
    @State private var sceneRepresentable: WindowSceneRepresentable
    @Binding private var isPresented: Bool
    private var itemID: AnyHashable?
    private var window: () -> NSWindow?

    init(isPresented: Binding<Bool>, itemID: AnyHashable?, window: @escaping () -> NSWindow?) {
        sceneRepresentable = .init(closeAction: { isPresented.wrappedValue = false })
        _isPresented = isPresented
        self.itemID = itemID
        self.window = window
    }

    func body(content: SceneContent) -> some Scene {
        content
            .onChange(of: isPresented, initial: true) { _, newValue in
                if newValue {
                    sceneRepresentable.open(window: window)
                } else {
                    sceneRepresentable.close()
                }
            }
            .onChange(of: itemID) { oldValue, newValue in
                guard isPresented, oldValue != nil, newValue != nil else { return }
                sceneRepresentable.reopen(window: window)
            }
    }
}
