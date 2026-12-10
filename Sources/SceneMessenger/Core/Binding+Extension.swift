/*
 Binding+Extension.swift
 SceneMessenger

 Created by Takuto Nakamura on 2026/12/10.
 
*/

import SwiftUI

extension Binding where Value == Bool {
    init<Item: Sendable>(presenceOf item: Binding<Item?>) {
        self.init(
            get: { item.wrappedValue != nil },
            set: { isPresented in
                if !isPresented {
                    item.wrappedValue = nil
                }
            }
        )
    }
}
