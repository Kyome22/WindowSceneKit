/*
 MultiWindowSceneRepresentable.swift
 WindowSceneKit

 Created by Takuto Nakamura on 2026/07/09.
 
*/

import SwiftUI

@MainActor final class MultiWindowSceneRepresentable: NSObject, NSWindowDelegate {
    var windows = [NSWindow]()
    var closeAction: () -> Void

    init(closeAction: @escaping () -> Void) {
        self.closeAction = closeAction
    }

    func open(windows instance: @autoclosure @escaping () -> [NSWindow]) {
        guard windows.isEmpty else { return }
        windows = instance()
        windows.forEach { window in
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            window.orderFrontRegardless()
        }
    }

    func close() {
        windows.forEach { $0.close() }
    }

    func windowWillClose(_ notification: Notification) {
        if let _window = notification.object as? NSWindow, windows.contains(_window) {
            windows.removeAll { $0 === _window }
            closeAction()
        }
    }
}
