/*
 MultiWindowScene.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/07/09.
 
*/

import SwiftUI

public struct MultiWindowScene<Payload: Sendable>: Scene {
    @Binding private var isPresented: Bool
    private var key: WindowSceneKey<Payload>
    private var windows: (Payload?) -> [NSWindow]

    public init(
        isPresented: Binding<Bool>,
        key: WindowSceneKey<Payload>,
        windows: @escaping (_ payload: Payload?) -> [NSWindow]
    ) {
        _isPresented = isPresented
        self.key = key
        self.windows = windows
    }

    public var body: some Scene {
        ModifiedContent(
            content: _EmptyScene(),
            modifier: MultiWindowSceneModifier(isPresented: $isPresented, key: key, windows: windows)
        )
    }
}
