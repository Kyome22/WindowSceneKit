/*
 WindowSceneRepresentable.swift
 SceneMessenger

 Created by Takuto Nakamura on 2024/12/10.
 
*/

import SwiftUI

@MainActor final class WindowSceneRepresentable: NSObject, NSWindowDelegate {
    var window: NSWindow?
    var closeAction: () -> Void

    init(closeAction: @escaping () -> Void) {
        self.closeAction = closeAction
    }

    func open(window makeWindow: () -> NSWindow?) {
        guard window == nil, let newWindow = makeWindow() else { return }
        window = newWindow
        newWindow.isReleasedWhenClosed = false
        newWindow.delegate = self
        newWindow.center()
        newWindow.orderFrontRegardless()
    }

    func close() {
        window?.close()
    }

    func reopen(window makeWindow: () -> NSWindow?) {
        let presentedWindow = window
        window = nil
        presentedWindow?.close()
        open(window: makeWindow)
    }

    func windowWillClose(_ notification: Notification) {
        if let _window = notification.object as? NSWindow, _window === window {
            window = nil
            closeAction()
        }
    }
}
