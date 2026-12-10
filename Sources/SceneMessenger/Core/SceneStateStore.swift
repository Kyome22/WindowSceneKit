/*
 SceneStateStore.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/12/09.
 
*/

import Foundation
import Observation

@MainActor @Observable final class SceneStateStore<Value: Sendable> {
    var value: Value
    @ObservationIgnored private var task: Task<Void, Never>?

    init(keyID: String, value: Value, nextValue: @escaping (SceneRequest) -> Value?) {
        self.value = value
        let observation: @MainActor () async -> Void = { [weak self] in
            for await sceneRequest in NotificationCenter.default.sceneRequests(for: keyID) {
                guard let self else { return }
                if let nextValue = nextValue(sceneRequest) {
                    self.value = nextValue
                }
            }
        }
        if #available(macOS 26.0, *) {
            task = Task.immediate(operation: observation)
        } else {
            task = Task(operation: observation)
        }
    }

    deinit {
        task?.cancel()
    }
}
