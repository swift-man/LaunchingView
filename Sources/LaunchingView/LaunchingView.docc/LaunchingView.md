# ``LaunchingView``

This is a SwiftUI view based on [The Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture).

## Overview

Use LaunchingView to show launch content while the app checks update, notice, and startup state.

When a force update or terminating notice is required, LaunchingView keeps the user on a blocking screen instead of closing the app. The action button opens the configured URL, and the update state is checked again when the app becomes active.

## Setup View
### Sync Process
```swift
import LaunchingView

@main
struct YourApp: App {
  var body: some Scene {
    WindowGroup {
      LaunchingView(
        content: {
          ContentView()
        },
        launchScreen: {
          LaunchScreenView()
        }
      )
    }
  }
}
```

### Sync Process Animation or Task
```swift
import LaunchingView

@main
struct YourApp: App {
  @State
  var isFinished = false

  var body: some Scene {
    WindowGroup {
      LaunchingView(
        content: {
          ContentView()
        },
        launchScreen: {
          VStack {
            Image("ImageName")
            Button {
              isFinished = true
            } label: {
              Text("Task Finish!!").foregroundColor(Color.red)
            }
          }
        },
        isFinished: $isFinished
      )
    }
  }
}
```

### Async Process
```swift
import LaunchingView

@main
struct YourApp: App {
  var body: some Scene {
    WindowGroup {
      AsyncLaunchingView<ContentView> {
        ContentView()
      }
    }
  }
}
```

## Dependencies
[LaunchingService](https://github.com/swift-man/LaunchingService) calls api using [FirebaseRemoteConfig](https://github.com/firebase/firebase-ios-sdk).

### Custom Your Keys
```swift
import Dependencies
import LaunchingService

extension RemoteConfigRegisterdKeys: DependencyKey {
  public static var liveValue = RemoteConfigRegisterdKeys(#...#)
}
```

### Custom Your Alert Default Text

```swift
import Dependencies
import LaunchingView

extension LaunchingAlertDefaultText: @retroactive DependencyKey {
  public static let liveValue = LaunchingAlertDefaultText(
    forceUpdate: .init(title: "필수 업데이트", done: "스토어 열기")
  )
}
```

앱 모듈 한 곳에서 위 확장을 선언합니다. 서버에서 제목이나 본문을 비워 보내면 해당 항목에 앱의 기본 문구를 사용합니다. 패키지가 제공하는 한국어·영어 문구를 그대로 쓰려면 `liveValue`에 `LaunchingAlertDefaultText()`를 지정합니다.
