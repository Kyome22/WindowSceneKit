/*
 SceneState.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/12/09.
 
*/

import SwiftUI

@MainActor @propertyWrapper public struct SceneState<Value: Sendable>: DynamicProperty, Sendable {
    @State var store: SceneStateStore<Value>

    public var wrappedValue: Value {
        get { store.value }
        nonmutating set { store.value = newValue }
    }

    public var projectedValue: Binding<Value> {
        .init(
            get: { wrappedValue },
            set: { wrappedValue = $0 }
        )
    }

    public init(wrappedValue: Bool = false, _ key: SceneKey) where Value == Bool {
        store = .init(keyID: key.id, value: wrappedValue) { sceneRequest in
            switch sceneRequest.sceneAction {
            case .open: true
            case .close: false
            }
        }
    }

    public init<Item: Sendable>(wrappedValue: Item? = nil, _ key: SceneItemKey<Item>) where Value == Item? {
        store = .init(keyID: key.id, value: wrappedValue) { sceneRequest in
            switch sceneRequest.sceneAction {
            case .open:
                if let item = sceneRequest.item as? Item {
                    .some(item)
                } else {
                    .none
                }
            case .close:
                .some(nil)
            }
        }
    }
}
