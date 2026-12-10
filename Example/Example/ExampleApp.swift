import SceneMessenger
import SwiftUI

struct Person: Identifiable, Sendable {
    let name: String

    var id: String { name }
}

struct Greeting: Sendable {
    let name: String
}

extension SceneKey {
    static var plainWindow: Self { .init("PlainWindow") }
    static var notice: Self { .init("NoticeAlert") }
}

extension SceneItemKey where Item == Person {
    static var person: Self { .init("PersonWindow") }
}

extension SceneItemKey where Item == Greeting {
    static var greeting: Self { .init("GreetingAlert") }
}

@main
struct ExampleApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @SceneState(.plainWindow) var isPlainWindowPresented = false
    @SceneState(.person) var person: Person?
    @SceneState(.notice) var isNoticePresented = false
    @SceneState(.greeting) var greeting: Greeting?
    @State var name: String = ""

    var body: some Scene {
        WindowGroup {
            Form {
                Section("Item") {
                    TextField("Name", text: $name)
                }
                Section("Window") {
                    Toggle("Plain window", isOn: $isPlainWindowPresented)
                    LabeledContent("Window with item") {
                        HStack {
                            Button("Open") {
                                SceneMessenger.open(.person, item: Person(name: name))
                            }
                            Button("Close") {
                                SceneMessenger.close(.person)
                            }
                        }
                    }
                }
                Section("Alert") {
                    LabeledContent("Plain alert") {
                        Button("Present") {
                            SceneMessenger.open(.notice)
                        }
                    }
                    LabeledContent("Alert with item") {
                        Button("Present") {
                            SceneMessenger.open(.greeting, item: Greeting(name: name))
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .frame(width: 400)
            .fixedSize()
        }
        .windowResizability(.contentSize)

        WindowScene(isPresented: $isPlainWindowPresented) {
            CustomWindow {
                ContentView(name: nil)
            }
        }

        WindowScene(item: $person) { person in
            CustomWindow {
                ContentView(name: person.name)
            }
        }

        AlertScene("Notice", isPresented: $isNoticePresented) {
            Button("OK") {}
        } message: {
            Text("This alert has no item.")
        }

        AlertScene("Greeting", item: $greeting) { _ in
            Button("OK") {}
        } message: { greeting in
            Text("Hello, \(greeting.name)!")
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
