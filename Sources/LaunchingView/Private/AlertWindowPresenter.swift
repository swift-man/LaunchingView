//
//  AlertWindowPresenter.swift
//
//

#if os(iOS)
import ComposableArchitecture
import SwiftUI
import UIKit

/// alert 상태를 본 화면과 같은 scene 의 별도 창에 표시합니다.
@available(iOS 16.0, *)
struct AlertWindowPresenter<Action: Equatable>: UIViewRepresentable {
  let alert: AlertState<Action>?
  /// 사용자가 버튼을 눌러 alert 가 닫힌 뒤, 닫힌 alert 와 버튼의 동작을 넘깁니다. 동작이 없는 버튼이면 `nil` 입니다.
  let onButtonTapped: (AlertState<Action>, Action?) -> Void

  func makeUIView(context: Context) -> AlertAnchorView<Action> {
    AlertAnchorView()
  }

  func updateUIView(_ view: AlertAnchorView<Action>, context: Context) {
    view.update(alert: alert, onButtonTapped: onButtonTapped)
  }

  static func dismantleUIView(_ view: AlertAnchorView<Action>, coordinator: ()) {
    view.update(alert: nil, onButtonTapped: { _, _ in })
  }
}

/// alert 창을 띄울 scene 을 알기 위해 본 화면에 붙이는 보이지 않는 view 입니다.
@available(iOS 16.0, *)
final class AlertAnchorView<Action: Equatable>: UIView {
  private var requestedAlert: AlertState<Action>?
  private var presentedAlert: AlertState<Action>?
  private var onButtonTapped: (AlertState<Action>, Action?) -> Void = { _, _ in }
  private var alertWindow: AlertWindow?
  // 앱이 전체 화면을 띄우면 본 화면이 창에서 빠져 `window` 가 nil 이 되므로 마지막 창을 기억합니다.
  private weak var hostWindow: UIWindow?

  override init(frame: CGRect) {
    super.init(frame: frame)
    isUserInteractionEnabled = false
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    guard let window else { return }
    hostWindow = window
    schedulePresentation()
  }

  func update(
    alert: AlertState<Action>?,
    onButtonTapped: @escaping (AlertState<Action>, Action?) -> Void
  ) {
    self.onButtonTapped = onButtonTapped
    requestedAlert = alert
    schedulePresentation()
  }

  /// SwiftUI 가 화면을 갱신하는 도중에 창을 바꾸지 않도록 다음 차례로 미룹니다.
  private func schedulePresentation() {
    guard requestedAlert != presentedAlert else { return }
    DispatchQueue.main.async { [self] in
      updatePresentation()
    }
  }

  private func updatePresentation() {
    guard requestedAlert != presentedAlert else { return }
    dismissPresentedAlert()

    guard let requestedAlert,
          let hostWindow,
          let scene = hostWindow.windowScene
    else { return }

    let window = AlertWindow(windowScene: scene)
    let rootViewController = AlertWindowRootViewController(hostWindow: hostWindow)
    window.rootViewController = rootViewController
    window.windowLevel = .alert
    window.tintColor = hostWindow.tintColor
    // 앱이 화면 모드를 고정했으면 alert 도 따릅니다.
    if traitCollection.userInterfaceStyle != scene.traitCollection.userInterfaceStyle {
      window.overrideUserInterfaceStyle = traitCollection.userInterfaceStyle
    }

    // 안내 종류가 바뀔 때는 이전 alert 창이 아직 떠 있을 수 있습니다. 곧 사라질 그 창 대신 앱의 창을 기억합니다.
    if let previousAlertWindow = scene.keyWindow as? AlertWindow {
      window.previousKeyWindow = previousAlertWindow.previousKeyWindow
    } else {
      window.previousKeyWindow = scene.keyWindow
    }
    alertWindow = window
    presentedAlert = requestedAlert
    window.makeKeyAndVisible()
    rootViewController.present(alertController(for: requestedAlert, in: window), animated: true)
  }

  private func alertController(
    for alert: AlertState<Action>,
    in window: UIWindow
  ) -> UIAlertController {
    let controller = UIAlertController(
      title: String(state: alert.title),
      message: alert.message.map { String(state: $0) },
      preferredStyle: .alert
    )
    let finish: (Action?) -> Void = { [weak self, weak window] action in
      // 바뀐 안내가 표시를 기다리고 있으면 그 안내가 이 창을 대신합니다.
      guard let self, let window, window === alertWindow, requestedAlert == alert else { return }
      requestedAlert = nil
      presentedAlert = nil
      closeAlertWindow()
      onButtonTapped(alert, action)
    }

    for button in alert.buttons {
      controller.addAction(UIAlertAction(button, action: finish))
    }
    if alert.buttons.isEmpty {
      controller.addAction(
        UIAlertAction(title: launchingText("done"), style: .cancel) { _ in finish(nil) }
      )
    }
    return controller
  }

  private func dismissPresentedAlert() {
    presentedAlert = nil
    alertWindow?.rootViewController?.dismiss(animated: false)
    closeAlertWindow()
  }

  private func closeAlertWindow() {
    guard let alertWindow else { return }
    // 쓰던 입력창의 키보드가 돌아오도록 원래 창에 입력을 돌려줍니다.
    if alertWindow.isKeyWindow {
      (alertWindow.previousKeyWindow ?? hostWindow)?.makeKey()
    }
    alertWindow.isHidden = true
    self.alertWindow = nil
  }
}

/// 닫을 때 입력을 돌려줄 앱의 창을 기억하는 alert 창입니다.
@available(iOS 16.0, *)
private final class AlertWindow: UIWindow {
  weak var previousKeyWindow: UIWindow?
}

/// alert 창이 앱의 화면 방향과 상태 막대를 바꾸지 않도록 본 화면의 설정을 따릅니다.
@available(iOS 16.0, *)
private final class AlertWindowRootViewController: UIViewController {
  private weak var hostWindow: UIWindow?

  init(hostWindow: UIWindow) {
    self.hostWindow = hostWindow
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private var hostViewController: UIViewController? {
    hostWindow?.rootViewController
  }

  override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
    hostViewController?.supportedInterfaceOrientations ?? super.supportedInterfaceOrientations
  }

  override var prefersStatusBarHidden: Bool {
    hostViewController?.prefersStatusBarHidden ?? super.prefersStatusBarHidden
  }

  override var preferredStatusBarStyle: UIStatusBarStyle {
    hostViewController?.preferredStatusBarStyle ?? super.preferredStatusBarStyle
  }
}
#endif
