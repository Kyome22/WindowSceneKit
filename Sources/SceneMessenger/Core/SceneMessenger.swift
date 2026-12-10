/*
 SceneMessenger.swift
 SceneMessenger

 Created by Takuto Nakamura on 2024/12/10.
 
*/

import Foundation

public enum SceneMessenger {
    public static func open(_ key: SceneKey) {
        post(SceneRequest(keyID: key.id, sceneAction: .open))
    }

    public static func open<Item: Sendable>(_ key: SceneItemKey<Item>, item: Item) {
        post(SceneRequest(keyID: key.id, sceneAction: .open, item: item))
    }

    public static func close(_ key: SceneKey) {
        post(SceneRequest(keyID: key.id, sceneAction: .close))
    }

    public static func close<Item: Sendable>(_ key: SceneItemKey<Item>) {
        post(SceneRequest(keyID: key.id, sceneAction: .close))
    }

    private static func post(_ sceneRequest: SceneRequest) {
        NotificationCenter.default.post(sceneRequest)
    }
}
