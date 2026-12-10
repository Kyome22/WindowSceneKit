/*
 WindowScene.swift
 SceneMessenger

 Created by Takuto Nakamura on 2024/12/10.
 
*/

import SwiftUI

public struct WindowScene: Scene {
    @Binding private var isPresented: Bool
    private var itemID: AnyHashable?
    private var window: () -> NSWindow?

    public init(isPresented: Binding<Bool>, window: @escaping () -> NSWindow) {
        _isPresented = isPresented
        itemID = nil
        self.window = window
    }

    public init<Item: Identifiable & Sendable>(item: Binding<Item?>, window: @escaping (Item) -> NSWindow) {
        _isPresented = Binding(presenceOf: item)
        itemID = item.wrappedValue.map { AnyHashable($0.id) }
        self.window = { item.wrappedValue.map(window) }
    }

    public var body: some Scene {
        ModifiedContent(
            content: _EmptyScene(),
            modifier: WindowSceneModifier(isPresented: $isPresented, itemID: itemID, window: window)
        )
    }
}
