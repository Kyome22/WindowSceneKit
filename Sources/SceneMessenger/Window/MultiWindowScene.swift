/*
 MultiWindowScene.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/07/09.
 
*/

import SwiftUI

public struct MultiWindowScene: Scene {
    @Binding private var isPresented: Bool
    private var itemID: AnyHashable?
    private var windows: () -> [NSWindow]

    public init(isPresented: Binding<Bool>, windows: @escaping () -> [NSWindow]) {
        _isPresented = isPresented
        itemID = nil
        self.windows = windows
    }

    public init<Item: Identifiable & Sendable>(item: Binding<Item?>, windows: @escaping (Item) -> [NSWindow]) {
        _isPresented = Binding(presenceOf: item)
        itemID = item.wrappedValue.map { AnyHashable($0.id) }
        self.windows = { item.wrappedValue.map(windows) ?? [] }
    }

    public var body: some Scene {
        ModifiedContent(
            content: _EmptyScene(),
            modifier: MultiWindowSceneModifier(isPresented: $isPresented, itemID: itemID, windows: windows)
        )
    }
}
