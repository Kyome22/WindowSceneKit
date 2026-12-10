/*
 SceneRequest.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/12/09.
 
*/

struct SceneRequest: Sendable {
    var keyID: String
    var sceneAction: SceneAction
    var item: (any Sendable)? = nil
}
