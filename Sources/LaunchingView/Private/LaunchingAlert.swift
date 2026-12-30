//
//  LaunchingAlert.swift
//
//

import ComposableArchitecture
import SwiftUI

@available(iOS 16.0, macOS 13, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension View {
  /// 앱이 띄워 둔 시트를 닫지 않고 alert 를 표시합니다.
  ///
  /// iOS 에서 본 화면 바깥에 붙인 SwiftUI `.alert` 는 뜨는 순간 본 화면이 띄워 둔 시트를 닫습니다.
  /// 그래서 iOS 에서는 본 화면 위의 별도 창에 표시합니다.
  @ViewBuilder
  func launchingAlert<Action: Equatable>(
    _ item: Binding<Store<AlertState<Action>, Action>?>
  ) -> some View {
#if os(iOS)
    background(
      AlertWindowPresenter(alert: item.wrappedValue?.withState { $0 }) { alert, action in
        // 버튼을 누르는 사이 안내가 바뀌었으면, 이전 안내의 버튼으로 새 안내를 닫지 않습니다.
        guard item.wrappedValue?.withState({ $0 }) == alert else { return }
        if let action {
          item.wrappedValue?.send(action)
        }
        if item.wrappedValue != nil {
          item.wrappedValue = nil
        }
      }
      .accessibilityHidden(true)
    )
#else
    alert(item)
#endif
  }
}
