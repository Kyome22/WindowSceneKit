/*
 Notification+Extension.swift
 SceneMessenger

 Created by Takuto Nakamura on 2024/12/10.
 
*/

import Foundation

extension Notification.Name {
    static let didRequestSceneAction = Notification.Name("SceneMessenger.didRequestSceneAction")
}

extension NotificationCenter {
    private static let sceneRequestKey = "sceneRequest"

    func post(_ sceneRequest: SceneRequest) {
        post(name: .didRequestSceneAction, object: nil, userInfo: [Self.sceneRequestKey: sceneRequest])
    }

    func sceneRequests(for keyID: String) -> AsyncCompactMapSequence<NotificationCenter.Notifications, SceneRequest> {
        notifications(named: .didRequestSceneAction).compactMap { notification in
            guard let sceneRequest = notification.userInfo?[Self.sceneRequestKey] as? SceneRequest,
                  sceneRequest.keyID == keyID else {
                return nil
            }
            return sceneRequest
        }
    }
}
