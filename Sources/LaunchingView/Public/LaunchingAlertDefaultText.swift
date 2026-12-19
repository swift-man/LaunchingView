//
//  LaunchingAlertDefaultText.swift
//  
//
//  Created by SwiftMan on 2023/02/12.
//

import Dependencies
import Foundation

@usableFromInline
func launchingText(_ key: String) -> String {
  Bundle.module.localizedString(forKey: key, value: nil, table: nil)
}

@available(iOS 16.0, macOS 13, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct LaunchingAlertDefaultText: Sendable {
  
  @available(iOS 16.0, macOS 13, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct ForceUpdate: Sendable {
    let title: String
    let message: String
    let done: String
    
    public init(title: String = launchingText("force.title"),
                message: String = launchingText("force.message"),
                done: String = launchingText("update")) {
      self.title = title
      self.message = message
      self.done = done
    }
  }
  
  @available(iOS 16.0, macOS 13, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct OptionalUpdate: Sendable {
    let title: String
    let message: String
    let cancel: String
    let done: String
    
    public init(title: String = launchingText("optional.title"),
                message: String = launchingText("optional.message"),
                cancel: String = launchingText("later"),
                done: String = launchingText("update")) {
      self.title = title
      self.message = message
      self.cancel = cancel
      self.done = done
    }
  }
  
  @available(iOS 16.0, macOS 13, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public struct Notice: Sendable {
    let title: String
    let message: String
    let cancel: String
    let done: String
    
    public init(title: String = Bundle.main.displayName.isEmpty ? launchingText("notice.title") : Bundle.main.displayName,
                message: String = "",
                cancel: String = launchingText("cancel"),
                done: String = launchingText("done")) {
      self.title = title
      self.message = message
      self.cancel = cancel
      self.done = done
    }
  }
  
  let forceUpdate: ForceUpdate
  let optionalUpdate: OptionalUpdate
  let notice: Notice
  
  public init(forceUpdate: ForceUpdate = ForceUpdate(),
              optionalUpdate: OptionalUpdate = OptionalUpdate(),
              notice: Notice = Notice()) {
    self.forceUpdate = forceUpdate
    self.optionalUpdate = optionalUpdate
    self.notice = notice
  }
}

@available(iOS 16.0, macOS 13, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension LaunchingAlertDefaultText: TestDependencyKey {
  public static var testValue: LaunchingAlertDefaultText {
    LaunchingAlertDefaultText()
  }
}

@available(iOS 16.0, macOS 13, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension DependencyValues {
  public var launchingAlertDefaultText: LaunchingAlertDefaultText {
    get { self[LaunchingAlertDefaultText.self] }
    set { self[LaunchingAlertDefaultText.self] = newValue }
  }
}
