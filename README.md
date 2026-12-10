# SceneMessenger

Opening and closing scenes such as windows and alerts from anywhere, with a type-safe item.

This package was formerly named WindowSceneKit.

## Requirements

- Development with Xcode 26.2+
  - `AlertScene(_:item:actions:message:)` and the Example app require Xcode 27+.
- Written in Swift 6.2
- Compatible with macOS 14.0+ (`AlertScene` requires macOS 15.0+)

## Usage

SceneMessenger lets you open and close scenes from a remote scope, such as a model layer that has no view.
Hold the presentation state with `@SceneState` instead of `@State`, and pass its binding to a scene in the same way as SwiftUI's `sheet(isPresented:)` and `sheet(item:)`.

### Scene keys

Define a key for each scene. Its id string must be unique across all scenes.

- `SceneKey` is for a scene that is either presented or not, like `isPresented:`.
- `SceneItemKey<Item>` is for a scene that presents an item, like `item:`.

```swift
extension SceneKey {
    static var plainWindow: Self { .init("PlainWindow") }
}

struct Person: Identifiable, Sendable {
    let name: String

    var id: String { name }
}

extension SceneItemKey where Item == Person {
    static var person: Self { .init("PersonWindow") }
}
```

### Scene state

`@SceneState` holds a `Bool` for a `SceneKey`, and an optional item for a `SceneItemKey`.

```swift
@SceneState(.plainWindow) var isPresented = false
@SceneState(.person) var person: Person?
```

### Requesting from a remote scope

```swift
// Request to open the specified scene.
SceneMessenger.open(.plainWindow)

// Request to open the specified scene with an item.
SceneMessenger.open(.person, item: Person(name: "Sakura"))

// Request to close the specified scene.
SceneMessenger.close(.person)
```

Because the key carries the item type, the item is delivered fully typed — no casting required.
`@SceneState` always holds the latest item, just like `@State`.
What happens when the item changes while the scene is presented depends on the scene, as described below.

Requests are delivered as notifications, so a request sent before the `@SceneState` is created is not delivered.
On macOS 26.0+, `@SceneState` starts observing as soon as it is created.
On earlier versions, it starts observing on the next turn of the main actor.

### Window

`WindowScene` displays an `NSWindow`.

```swift
@main
struct SampleApp: App {
    @SceneState(.plainWindow) var isPresented = false
    @SceneState(.person) var person: Person?

    var body: some Scene {
        WindowScene(isPresented: $isPresented) {
            CustomWindow(content: { ContentView() })
        }

        WindowScene(item: $person) { person in
            CustomWindow(content: { ContentView(name: person.name) })
        }
    }
}
```

```swift
final class CustomWindow: NSWindow {
    init<Content: View>(@ViewBuilder content: () -> Content) {
        super.init(
            contentRect: .zero,
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        level = .floating
        collectionBehavior = [.canJoinAllSpaces]
        contentView = NSHostingView(rootView: content())
    }
}
```

Like `sheet(item:)`, `WindowScene(item:window:)` requires the item to be `Identifiable`.
When the item's `id` changes while the window is presented, the window is closed and created again with the new item.

`MultiWindowScene` works the same way, but its closure returns an array of windows.

### Alert

Pass the binding to SwiftUI's `AlertScene` (macOS 15.0+).

```swift
struct Greeting: Sendable {
    let name: String
}

extension SceneKey {
    static var notice: Self { .init("NoticeAlert") }
}

extension SceneItemKey where Item == Greeting {
    static var greeting: Self { .init("GreetingAlert") }
}

@main
struct SampleApp: App {
    @SceneState(.notice) var isNoticePresented = false
    @SceneState(.greeting) var greeting: Greeting?

    var body: some Scene {
        AlertScene("Notice", isPresented: $isNoticePresented) {
            Button("OK") {}
        }

        AlertScene("Greeting", item: $greeting) { _ in
            Button("OK") {}
        } message: { greeting in
            Text("Hello, \(greeting.name)!")
        }
    }
}
```

> [!NOTE]
> `AlertScene` presents the alert modally and does not follow changes to its binding while the alert is on screen.
> A close request updates the state but leaves the alert on screen until the user dismisses it, and opening it again with another item does not update the presented alert.
> Use `close` for windows only.

## Migration from WindowSceneKit

- Replace the package URL and `import WindowSceneKit` with `SceneMessenger`.
- Replace `WindowSceneKey<Void>` with `SceneKey`, and `WindowSceneKey<Payload>` with `SceneItemKey<Item>`.
- Replace `@WindowState` with `@SceneState`.
  - A window without a payload keeps `@SceneState(.key) var isPresented = false`.
  - A window with a payload declares `@SceneState(.key) var item: Item?` instead.
- Replace `WindowSceneMessenger.request(.open, for:payload:)` with `SceneMessenger.open(_:)` or `SceneMessenger.open(_:item:)`, and `WindowSceneMessenger.request(.close, for:)` with `SceneMessenger.close(_:)`.
- Remove the `key` argument from `WindowScene` and `MultiWindowScene`.
  - A window without a payload uses `WindowScene(isPresented:window:)`, whose closure takes no argument.
  - A window with a payload uses `WindowScene(item:window:)`, whose closure takes a non-optional item. The item must be `Identifiable`.

Some behaviors have changed:

- A window with a payload can no longer be opened without one. In WindowSceneKit, it opened with a `nil` payload.
- Opening a window that is already presented with an item whose `id` differs recreates the window with the new item. In WindowSceneKit, the window kept its content, and the new payload was never shown.

## Privacy Manifest

This library does not collect or track user information, so it does not include a PrivacyInfo.xcprivacy file.
