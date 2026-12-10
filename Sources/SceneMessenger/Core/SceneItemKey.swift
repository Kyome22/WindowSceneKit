/*
 SceneItemKey.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/12/10.
 
*/

public struct SceneItemKey<Item: Sendable>: Sendable {
    public let id: String

    public init(_ id: String) {
        self.id = id
    }
}
