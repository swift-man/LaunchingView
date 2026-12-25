import ComposableArchitecture
import Foundation
import LaunchingService
import SwiftUI
import Testing
@testable import LaunchingView

// The test module is in the same package, so it omits @retroactive.
extension LaunchingAlertDefaultText: DependencyKey {
  public static let liveValue = LaunchingAlertDefaultText(
    forceUpdate: .init(title: "필수 업데이트", done: "스토어 열기")
  )
}

@Suite("LaunchingView")
@MainActor
struct LaunchingViewTests {
  @Test
  func launchingViewInitializesWithDefaultCompletionState() {
    let view = LaunchingView(
      content: {
        Text("Content")
      },
      launchScreen: {
        Text("Launch")
      }
    )

    #expect(!String(describing: type(of: view)).isEmpty)
  }

  @Test
  func launchingViewInitializesWithCustomCompletionState() {
    let view = LaunchingView(
      content: {
        Text("Content")
      },
      launchScreen: {
        Text("Launch")
      },
      isFinished: .constant(false)
    )

    #expect(!String(describing: type(of: view)).isEmpty)
  }

  @Test
  func asyncLaunchingViewInitializes() {
    let view = AsyncLaunchingView {
      Text("Content")
    }

    #expect(!String(describing: type(of: view)).isEmpty)
  }

  @Test
  func appLiveDefaultsReachBlockingScreen() {
    let store = Store(initialState: Launching.State()) {
      Launching()
    } withDependencies: {
      $0.context = .live
    }
    let url = URL(string: "https://example.com/update")!
    store.send(.setAppUpdateStatus(.forcedUpdateRequired(
      UpdateAlert(title: "", message: "Server message", alertDoneLinkURL: url)
    )))

    #expect(store.blockingAlert == Launching.State.BlockingAlert(
      kind: .update,
      title: "필수 업데이트",
      message: "Server message",
      buttonTitle: "스토어 열기",
      linkURL: url
    ))
  }

  @Test(arguments: ["en", "ko"])
  func localizedAlertResources(_ language: String) throws {
    let directory = try #require(Bundle.module.url(forResource: language, withExtension: "lproj"))
    let data = try Data(contentsOf: directory.appendingPathComponent("Localizable.strings"))
    let strings = try PropertyListDecoder().decode([String: String].self, from: data)
    for key in ["force.title", "force.message", "optional.title", "optional.message",
                "notice.title", "update", "later", "cancel", "done"] {
      let value = try #require(strings[key])
      #expect(!value.isEmpty && value != key)
    }
    #expect(strings["update"] == (language == "ko" ? "업데이트" : "Update"))
  }

  @Test
  func emptyUpdateUsesLocalizedDefaults() async {
    let url = URL(string: "https://example.com/update")!
    let status = AppUpdateStatus.forcedUpdateRequired(
      UpdateAlert(title: "", message: "", alertDoneLinkURL: url)
    )
    let defaults = LaunchingAlertDefaultText()
    let force = defaults.forceUpdate
    #expect(["Update required", "업데이트가 필요합니다"].contains(force.title))
    #expect(["Update", "업데이트"].contains(force.done))
    #expect(!force.message.isEmpty && force.message != "force.message")
    #expect(["Later", "나중에"].contains(defaults.optionalUpdate.cancel))
    #expect(defaults.optionalUpdate.done == force.done)

    let store = TestStore(initialState: Launching.State()) {
      Launching()
    }
    await store.send(.setAppUpdateStatus(status)) {
      $0.appUpdateStatus = status
      $0.blockingAlert = Launching.State.BlockingAlert(
        kind: .update,
        title: force.title,
        message: force.message,
        buttonTitle: force.done,
        linkURL: url
      )
    }.finish()
  }

  @Test
  func launchingAlertDefaultTextCanBeCustomized() {
    let defaultText = LaunchingAlertDefaultText(
      forceUpdate: .init(
        title: "Force update",
        message: "Please update now",
        done: "Update"
      ),
      optionalUpdate: .init(
        title: "Optional update",
        message: "A new version is available",
        cancel: "Later",
        done: "Update"
      ),
      notice: .init(
        title: "Notice",
        message: "Hello",
        cancel: "Close",
        done: "Open"
      )
    )

    #expect(defaultText.forceUpdate.title == "Force update")
    #expect(defaultText.forceUpdate.message == "Please update now")
    #expect(defaultText.forceUpdate.done == "Update")
    #expect(defaultText.optionalUpdate.cancel == "Later")
    #expect(defaultText.notice.done == "Open")
  }

  @Test
  func optionalUpdateDoneOpensActionURL() async {
    let stateURL = URL(string: "https://example.com/state-optional")!
    let actionURL = URL(string: "https://example.com/action-optional")!
    let recorder = ExternalActionRecorder()
    let store = TestStore(
      initialState: Launching.State(
        appUpdateStatus: .optionalUpdateRequired(
          UpdateAlert(
            title: "",
            message: "",
            alertDoneLinkURL: stateURL
          )
        ),
        optionalUpdateAlert: AlertState {
          TextState("Optional update")
        } actions: {
          ButtonState(action: .doneTapped(appStoreURL: actionURL)) {
            TextState("Update")
          }
        }
      )
    ) {
      Launching()
    }
    store.dependencies.openURL = OpenURLEffect { url in
      await recorder.open(url)
      return true
    }

    await store.send(
      .optionalUpdateAlert(.presented(.doneTapped(appStoreURL: actionURL)))
    ) {
      $0.optionalUpdateAlert = nil
      $0.isOptionalUpdateDismissed = true
    }.finish()

    #expect(await recorder.openedURLs() == [actionURL])
  }

  @Test
  func forceUpdateShowsBlockingViewAndOpensURL() async {
    let url = URL(string: "https://example.com/force")!
    let status = AppUpdateStatus.forcedUpdateRequired(
      UpdateAlert(
        title: "Force update",
        message: "Please update now",
        alertDoneLinkURL: url
      )
    )
    let recorder = ExternalActionRecorder()
    let store = TestStore(
      initialState: Launching.State(displayContentView: true)
    ) {
      Launching()
    }
    store.dependencies.launchingAlertDefaultText = LaunchingAlertDefaultText(
      forceUpdate: .init(done: "Update")
    )
    store.dependencies.openURL = OpenURLEffect { url in
      await recorder.open(url)
      return true
    }

    await store.send(.setAppUpdateStatus(status)) {
      $0.appUpdateStatus = status
      $0.displayContentView = false
      $0.blockingAlert = Launching.State.BlockingAlert(
        kind: .update,
        title: "Force update",
        message: "Please update now",
        buttonTitle: "Update",
        linkURL: url
      )
    }.finish()

    await store.send(.blockingAlertButtonTapped(linkURL: url)).finish()

    #expect(await recorder.openedURLs() == [url])
  }

  @Test
  func terminatingNoticeShowsBlockingViewAndOpensURL() async {
    let url = URL(string: "https://example.com/notice")!
    let status = AppUpdateStatus.notice(
      NoticeAlert(
        title: "Notice",
        message: "Please read",
        isAppTerminated: true,
        doneURL: url
      )
    )
    let recorder = ExternalActionRecorder()
    let store = TestStore(
      initialState: Launching.State(displayContentView: true)
    ) {
      Launching()
    }
    store.dependencies.launchingAlertDefaultText = LaunchingAlertDefaultText(
      notice: .init(done: "Open")
    )
    store.dependencies.openURL = OpenURLEffect { url in
      await recorder.open(url)
      return true
    }

    await store.send(.setAppUpdateStatus(status)) {
      $0.appUpdateStatus = status
      $0.displayContentView = false
      $0.blockingAlert = Launching.State.BlockingAlert(
        kind: .notice,
        title: "Notice",
        message: "Please read",
        buttonTitle: "Open",
        linkURL: url
      )
    }.finish()

    await store.send(.blockingAlertButtonTapped(linkURL: url)).finish()

    #expect(await recorder.openedURLs() == [url])
  }

  @Test
  func fetchErrorClearsOtherAlertStates() async {
    let store = TestStore(
      initialState: Launching.State(
        optionalUpdateAlert: AlertState {
          TextState("Optional update")
        },
        noticeAlert: AlertState {
          TextState("Notice")
        }
      )
    ) {
      Launching()
    }

    await store.send(.showFetchErrorAlert(errorMessage: "Network failed")) {
      $0.optionalUpdateAlert = nil
      $0.noticeAlert = nil
      $0.appUpdateFetchErrorAlert = AlertState {
        TextState(Bundle.main.displayName)
      } message: {
        TextState("Network failed")
      }
    }
  }

  @Test
  func fetchErrorDismissRequestsRefresh() async {
    let store = TestStore(
      initialState: Launching.State(
        appUpdateFetchErrorAlert: AlertState {
          TextState("LaunchingView")
        } message: {
          TextState("Network failed")
        }
      )
    ) {
      Launching()
    }
    store.dependencies.launchingService = StubLaunchingService(status: .valid)

    await store.send(.appUpdateFetchErrorAlert(.dismiss)) {
      $0.appUpdateFetchErrorAlert = nil
    }

    await store.receive(.fetchAppUpdateStatus) {
      $0.isFetching = true
    }

    await store.receive(.setAppUpdateStatus(.valid)) {
      $0.isFetching = false
      $0.appUpdateStatus = .valid
      $0.displayContentView = true
      $0.blockingAlert = nil
      $0.optionalUpdateAlert = nil
      $0.noticeAlert = nil
    }
  }

  @Test
  func fetchCancellationClearsFetchingWithoutShowingAlert() async {
    let store = TestStore(
      initialState: Launching.State()
    ) {
      Launching()
    }
    store.dependencies.launchingService = CancellingLaunchingService()

    await store.send(.fetchAppUpdateStatus) {
      $0.isFetching = true
    }

    await store.receive(.fetchAppUpdateStatusCancelled) {
      $0.isFetching = false
    }
  }

  @Test
  func noticeDismissOpensDoneURL() async {
    let url = URL(string: "https://example.com/notice")!
    let status = AppUpdateStatus.notice(
      NoticeAlert(
        title: "Notice",
        message: "Please read",
        isAppTerminated: false,
        doneURL: url
      )
    )
    let recorder = ExternalActionRecorder()
    let store = TestStore(
      initialState: Launching.State(
        appUpdateStatus: status,
        noticeAlert: AlertState {
          TextState("Notice")
        } message: {
          TextState("Please read")
        }
      )
    ) {
      Launching()
    }
    store.dependencies.openURL = OpenURLEffect { url in
      await recorder.open(url)
      return true
    }

    await store.send(.noticeAlert(.dismiss)) {
      $0.noticeAlert = nil
      $0.isNoticeDismissed = true
    }.finish()

    #expect(await recorder.openedURLs() == [url])
  }

  @Test
  func returningFromNoticeLinkLeavesAppUsable() async {
    let status = AppUpdateStatus.notice(
      NoticeAlert(
        title: "Notice",
        message: "Please read",
        isAppTerminated: false,
        doneURL: URL(string: "https://example.com/notice")!
      )
    )
    let recorder = ExternalActionRecorder()
    let store = Store(initialState: Launching.State()) {
      Launching()
    } withDependencies: {
      $0.launchingService = StubLaunchingService(status: status)
      $0.openURL = OpenURLEffect { url in
        await recorder.open(url)
        return true
      }
    }

    await store.send(.fetchAppUpdateStatus).finish()
    #expect(store.withState(\.noticeAlert) != nil)

    await store.send(.noticeAlert(.dismiss)).finish()
    #expect(await recorder.openedURLs().count == 1)

    // The user returns from the link and the scene becomes active again.
    await store.send(.fetchAppUpdateStatus).finish()
    #expect(store.withState(\.noticeAlert) == nil)
    #expect(store.withState(\.displayContentView))
  }

  @Test
  func postponedOptionalUpdateStaysClosedWhenFetchedAgain() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))
    #expect(store.withState(\.optionalUpdateAlert) != nil)

    store.send(.optionalUpdateAlert(.dismiss))
    // The user leaves the app and the scene becomes active again.
    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))

    #expect(store.withState(\.optionalUpdateAlert) == nil)
    #expect(store.withState(\.displayContentView))
  }

  @Test
  func optionalUpdateStaysClosedAfterReturningFromTheStore() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    } withDependencies: {
      $0.openURL = OpenURLEffect { _ in true }
    }
    let status = optionalUpdate(message: "New version")

    store.send(.setAppUpdateStatus(status))
    await store.send(
      .optionalUpdateAlert(.presented(.doneTapped(appStoreURL: URL(string: "https://example.com/store")!)))
    ).finish()
    store.send(.setAppUpdateStatus(status))

    #expect(store.withState(\.optionalUpdateAlert) == nil)
  }

  @Test
  func openOptionalUpdateStaysOpenWhenFetchedAgain() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))
    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))

    #expect(store.withState(\.optionalUpdateAlert) != nil)
  }

  @Test(arguments: [AppUpdateStatus.valid, notice(message: "Please read")])
  func postponedOptionalUpdateIsShownAgainAfterAnotherStatus(_ other: AppUpdateStatus) async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))
    store.send(.optionalUpdateAlert(.dismiss))
    store.send(.setAppUpdateStatus(other))
    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))

    #expect(store.withState(\.optionalUpdateAlert) != nil)
  }

  @Test
  func changedOptionalUpdateIsShownAfterPreviousOneWasPostponed() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(optionalUpdate(message: "New version")))
    store.send(.optionalUpdateAlert(.dismiss))
    store.send(.setAppUpdateStatus(optionalUpdate(message: "Newer version")))

    #expect(store.withState(\.optionalUpdateAlert) != nil)
    #expect(store.withState(\.isOptionalUpdateDismissed) == false)
  }

  @Test
  func openNoticeStaysOpenWhenFetchedAgain() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(notice(message: "Please read")))
    store.send(.setAppUpdateStatus(notice(message: "Please read")))

    #expect(store.withState(\.noticeAlert) != nil)
  }

  @Test(arguments: [
    AppUpdateStatus.valid,
    .notice(NoticeAlert(title: "Notice", message: "Please read", isAppTerminated: true, doneURL: nil)),
  ])
  func dismissedNoticeIsShownAgainAfterAnotherStatus(_ other: AppUpdateStatus) async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(notice(message: "Please read")))
    store.send(.noticeAlert(.dismiss))
    store.send(.setAppUpdateStatus(other))
    store.send(.setAppUpdateStatus(notice(message: "Please read")))

    #expect(store.withState(\.noticeAlert) != nil)
  }

  @Test
  func changedNoticeIsShownAfterPreviousOneWasDismissed() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    }

    store.send(.setAppUpdateStatus(notice(message: "Please read")))
    store.send(.noticeAlert(.dismiss))
    store.send(.setAppUpdateStatus(notice(message: "Extended by an hour")))

    #expect(store.withState(\.noticeAlert) != nil)
    #expect(store.withState(\.isNoticeDismissed) == false)
  }

  @Test
  func dismissedNoticeStaysClosedAfterFetchError() async {
    let store = Store(initialState: Launching.State()) {
      Launching()
    } withDependencies: {
      $0.launchingService = StubLaunchingService(status: notice(message: "Please read"))
    }

    store.send(.setAppUpdateStatus(notice(message: "Please read")))
    store.send(.noticeAlert(.dismiss))
    store.send(.showFetchErrorAlert(errorMessage: "Network failed"))
    await store.send(.appUpdateFetchErrorAlert(.dismiss)).finish()

    #expect(store.withState(\.isFetching) == false)
    #expect(store.withState(\.noticeAlert) == nil)
  }

  @Test
  func fetchWhileFetchingRefreshesAgainAfterCurrentStatusFinishes() async {
    let url = URL(string: "https://example.com/force")!
    let forceStatus = AppUpdateStatus.forcedUpdateRequired(
      UpdateAlert(
        title: "Force update",
        message: "Please update now",
        alertDoneLinkURL: url
      )
    )
    let store = TestStore(
      initialState: Launching.State(isFetching: true)
    ) {
      Launching()
    }
    store.dependencies.launchingAlertDefaultText = LaunchingAlertDefaultText(
      forceUpdate: .init(done: "Update")
    )
    store.dependencies.launchingService = StubLaunchingService(status: .valid)

    await store.send(.fetchAppUpdateStatus) {
      $0.hasPendingFetch = true
    }

    await store.send(.setAppUpdateStatus(forceStatus)) {
      $0.isFetching = false
      $0.hasPendingFetch = false
      $0.appUpdateStatus = forceStatus
      $0.displayContentView = false
      $0.blockingAlert = Launching.State.BlockingAlert(
        kind: .update,
        title: "Force update",
        message: "Please update now",
        buttonTitle: "Update",
        linkURL: url
      )
    }

    await store.receive(.fetchAppUpdateStatus) {
      $0.isFetching = true
    }

    await store.receive(.setAppUpdateStatus(.valid)) {
      $0.isFetching = false
      $0.appUpdateStatus = .valid
      $0.displayContentView = true
      $0.blockingAlert = nil
      $0.optionalUpdateAlert = nil
      $0.noticeAlert = nil
    }
  }
}

private func optionalUpdate(message: String) -> AppUpdateStatus {
  .optionalUpdateRequired(
    UpdateAlert(title: "Update", message: message, alertDoneLinkURL: URL(string: "https://example.com/store")!)
  )
}

/// 닫을 수 있고 링크가 없는 공지
private func notice(message: String) -> AppUpdateStatus {
  .notice(NoticeAlert(title: "Notice", message: message, isAppTerminated: false, doneURL: nil))
}

private final class StubLaunchingService: LaunchingInteractable {
  private let status: AppUpdateStatus

  init(status: AppUpdateStatus) {
    self.status = status
  }

  func fetchAppUpdateStatus() async throws -> AppUpdateStatus {
    status
  }
}

private final class CancellingLaunchingService: LaunchingInteractable {
  func fetchAppUpdateStatus() async throws -> AppUpdateStatus {
    throw CancellationError()
  }
}

private actor ExternalActionRecorder {
  private var urls: [URL] = []

  func open(_ url: URL) {
    urls.append(url)
  }

  func openedURLs() -> [URL] {
    urls
  }
}
